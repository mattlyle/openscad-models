#!/usr/bin/env python3
"""
prepare-blucifer-horse.py --scale S --grow G [--source PATH] [--output PATH]

Makes assets/Blucifer_horse_fixed.stl, the horse blucifer.scad imports, from assets/Blucifer.stl:

    1. converts inches to mm
    2. keeps only the horse, the largest connected piece, dropping the old base, its letters and a
       few stray slivers around the head
    3. makes it manifold (one edge in the original is shared by four faces) so OpenSCAD can cut it
    4. cuts the hooves off flat at the top of the old base (CUT_Z)
    5. grows the whole surface outward by G mm, measured at the printed size, so thin parts like
       the legs, tail tips, ears and mane get thicker while the body barely changes

The output stays at 1x, in the same coordinates as the source (just in mm), so the measurements in
blucifer.scad still line up. The growth has to be in printed mm though, so it's divided by S, which
must match horse_scale in blucifer.scad; the model checks that against the values recorded in its
measurements, so update those whenever this is re-run with different numbers.

Needs numpy and manifold3d (pip install numpy manifold3d); OpenSCAD's own minkowski() would take
far too long on a mesh this size.
"""

import argparse
import struct
import sys
from pathlib import Path

import manifold3d
import numpy as np

####################################################################################

ASSETS_PATH = Path(__file__).resolve().parent.parent / "assets"

INCH = 25.4

# top of the old base in mm, where the hooves are cut
CUT_Z = 24.9

# facets on the sphere the surface is grown with
GROW_SPHERE_SEGMENTS = 16

####################################################################################


def read_binary_stl(path):
    data = path.read_bytes()
    (count,) = struct.unpack_from("<I", data, 80)
    record = np.dtype([("normal", "<f4", 3), ("vertices", "<f4", (3, 3)), ("attribute", "<u2")])
    triangles = np.frombuffer(data, dtype=record, count=count, offset=84)
    return triangles["vertices"].astype(np.float64)


def write_binary_stl(path, vertices, faces):
    corners = vertices[faces]
    normals = np.cross(corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0])
    lengths = np.linalg.norm(normals, axis=1, keepdims=True)
    normals = np.divide(normals, lengths, out=np.zeros_like(normals), where=lengths > 0)
    record = np.dtype([("normal", "<f4", 3), ("vertices", "<f4", (3, 3)), ("attribute", "<u2")])
    triangles = np.zeros(len(faces), dtype=record)
    triangles["normal"] = normals
    triangles["vertices"] = corners
    with path.open("wb") as f:
        f.write(b"prepare-blucifer-horse.py".ljust(80, b" "))
        f.write(struct.pack("<I", len(faces)))
        f.write(triangles.tobytes())


def merge_vertices(corners):
    """Indexed mesh from a triangle soup, joining corners at exactly the same position."""
    vertices, faces = np.unique(corners.reshape(-1, 3), axis=0, return_inverse=True)
    return vertices, faces.reshape(-1, 3)


def largest_piece(faces):
    """The faces of the largest group joined through edges shared by exactly two faces; corners,
    and edges where the slivers around the head meet the horse, don't count."""
    parent = np.arange(len(faces))

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    faces_on_edge = {}
    for face_index, (a, b, c) in enumerate(faces):
        for edge in ((a, b), (b, c), (c, a)):
            faces_on_edge.setdefault((min(edge), max(edge)), []).append(face_index)
    for edge_faces in faces_on_edge.values():
        if len(edge_faces) == 2:
            parent[root(edge_faces[0])] = root(edge_faces[1])
    face_roots = np.array([root(i) for i in range(len(faces))])
    roots, counts = np.unique(face_roots, return_counts=True)
    return faces[face_roots == roots[np.argmax(counts)]]


def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("--scale", type=float, required=True, help="horse_scale in blucifer.scad")
    parser.add_argument(
        "--grow", type=float, required=True, help="mm to grow the surface, at the printed size"
    )
    parser.add_argument("--source", type=Path, default=ASSETS_PATH / "Blucifer.stl")
    parser.add_argument("--output", type=Path, default=ASSETS_PATH / "Blucifer_horse_fixed.stl")
    args = parser.parse_args()

    vertices, faces = merge_vertices(read_binary_stl(args.source) * INCH)
    print(f"{args.source.name}: {len(faces)} triangles")

    # drop triangles with two corners at the same point, and repeats of the same triangle
    faces = faces[(faces[:, 0] != faces[:, 1]) & (faces[:, 1] != faces[:, 2])
                  & (faces[:, 0] != faces[:, 2])]
    _, first = np.unique(np.sort(faces, axis=1), axis=0, return_index=True)
    faces = faces[np.sort(first)]

    faces = largest_piece(faces)
    used, faces = np.unique(faces, return_inverse=True)
    vertices, faces = vertices[used], faces.reshape(-1, 3)
    print(f"horse: {len(faces)} triangles")

    horse = manifold3d.Manifold(
        manifold3d.Mesh(
            vert_properties=vertices.astype(np.float32), tri_verts=faces.astype(np.uint32)
        )
    )
    if horse.status() != manifold3d.Error.NoError:
        sys.exit(f"couldn't make the horse manifold: {horse.status()}")

    horse = horse.trim_by_plane((0, 0, 1), CUT_Z)
    if args.grow > 0:
        sphere = manifold3d.Manifold.sphere(args.grow / args.scale, GROW_SPHERE_SEGMENTS)
        horse = horse.minkowski_sum(sphere)
        # growing pushes the hooves down past the cut too, so cut them flat again
        horse = horse.trim_by_plane((0, 0, 1), CUT_Z)

    mesh = horse.to_mesh()
    vertices = np.asarray(mesh.vert_properties)[:, :3]
    write_binary_stl(args.output, vertices, np.asarray(mesh.tri_verts))
    print(
        f"{args.output.name}: {len(mesh.tri_verts)} triangles, "
        f"z {vertices[:, 2].min():.2f} to {vertices[:, 2].max():.2f}"
    )


if __name__ == "__main__":
    main()
