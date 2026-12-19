#!/usr/bin/env python3
"""
combiner.py <model.scad>

Makes the files to share a model, on MakerWorld for example, in a makerworld/ folder next to the model:

    makerworld/source-<model>.scad      the model and everything it includes or uses, in one file
    makerworld/source-<asset name>      every file the model loads (meshes, svgs, images, fonts)
    makerworld/.gitignore               keeps the folder out of git

The folder is emptied first, so it only ever holds one model's files.

Combining:

    include <x.scad>     is replaced by the whole of x.scad, comments and all, between two marker comments
    use <x.scad>         is replaced by just the module and function definitions in x.scad, which is all
                         OpenSCAD's use brings in, plus the top level variables of x.scad they read, since they
                         can see those where they are
    use <x.ttf>          (a font) is copied over like any other asset

Files are found the way OpenSCAD finds them: next to the file doing the including first, then in the library
folders. A file that's already been pulled in is skipped the second time. Two files defining the same module or
function stop the combine, and so does a variable copied over from a used file that's set somewhere else too.

Assets are found by their paths: any string in the code that names a real file with an asset extension, relative
to the file the string is in (or else the model), is copied over as source-<its name> and the string is changed to
the new name. The "source-" prefix marks them as the files the .scad needs, not files to print.

Once written, the combined file is checked by running OpenSCAD on it for every render mode it has (a CSG export,
which runs all the code, asserts included, but doesn't build the geometry), next to the same run on the original
model; any warning or error the original doesn't have stops with the details. Pass --no-check to skip this.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

CONFIG_PATH = Path.home() / ".config" / "build-openscad" / "config.env"

OUTPUT_DIR_NAME = "makerworld"
SOURCE_PREFIX = "source-"

# the files a string in a model can point to that get copied over with it
ASSET_EXTENSIONS = (
    ".stl", ".3mf", ".obj", ".off", ".amf", ".svg", ".dxf", ".png", ".jpg", ".jpeg", ".dat", ".csv", ".ttf",
    ".otf" )

# fonts are loaded with use <font.ttf>, not by a string
FONT_EXTENSIONS = ( ".ttf", ".otf" )

INCLUDE_PATTERN = re.compile( r'^[ \t]*(include|use)[ \t]*<([^>]+)>', re.MULTILINE )
DEFINITION_PATTERN = re.compile( r'(module|function)\s+([A-Za-z_$][\w$]*)\s*\(' )
ASSIGNMENT_PATTERN = re.compile( r'([A-Za-z_]\w*)\s*=(?!=)' )
IDENTIFIER_PATTERN = re.compile( r'[A-Za-z_$][\w$]*' )
RENDER_MODE_PATTERN = re.compile( r'^\s*(?://\s*)?render_mode\s*=\s*"([^"]+)"\s*;', re.MULTILINE )

GITIGNORE_TEXT = "# made by combiner.py, nothing here goes in git\n*\n"

########################################################################################################################


def Fail( message ):
    sys.stdout.flush()
    print( "error: " + message, file = sys.stderr )
    sys.exit( 1 )

########################################################################################################################


def ReadConfig():
    config = {}
    if CONFIG_PATH.is_file():
        for line in CONFIG_PATH.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith( "#" ) or "=" not in line:
                continue
            key, value = line.split( "=", 1 )
            config[ key.strip() ] = value.strip().strip( '"' ).strip( "'" )
    return config

########################################################################################################################


def FindOpenscad( config ):
    openscad = config.get( "OPENSCAD" ) or shutil.which( "openscad-nightly" ) or shutil.which( "openscad" )
    if not openscad:
        Fail( "could not find openscad-nightly or openscad on the PATH (or set OPENSCAD in %s)" % CONFIG_PATH )
    return openscad

########################################################################################################################


def LibraryDirs():
    """Where OpenSCAD looks for libraries that a model includes or uses."""
    dirs = [ Path( path ) for path in os.environ.get( "OPENSCADPATH", "" ).split( os.pathsep ) if path ]
    user_libraries = Path.home() / ".local" / "share" / "OpenSCAD" / "libraries"
    return dirs + [ user_libraries, Path( "/usr/share/openscad/libraries" ) ]

########################################################################################################################


def FindFile( name, including_path ):
    """The file an include or use names, found next to the including file first, then in the libraries."""
    for base in [ including_path.parent ] + LibraryDirs():
        if ( base / name ).is_file():
            return ( base / name ).resolve()
    Fail( "%s pulls in %s, which can't be found next to it or in the OpenSCAD libraries" % ( including_path, name ) )

########################################################################################################################


def Segments( text ):
    """Splits OpenSCAD text into ( kind, start, end ) pieces, kind being code, string or comment, so the code can be
    read without tripping over brackets or slashes inside strings and comments."""
    segments = []
    i = 0
    code_start = 0
    while i < len( text ):
        if text.startswith( "//", i ):
            end = text.find( "\n", i )
            end = len( text ) if end == -1 else end
            kind = "comment"
        elif text.startswith( "/*", i ):
            end = text.find( "*/", i + 2 )
            end = len( text ) if end == -1 else end + 2
            kind = "comment"
        elif text[ i ] == '"':
            end = i + 1
            while end < len( text ) and text[ end ] != '"':
                end += 2 if text[ end ] == "\\" else 1
            end = min( end + 1, len( text ) )
            kind = "string"
        else:
            i += 1
            continue

        if code_start < i:
            segments.append( ( "code", code_start, i ) )
        segments.append( ( kind, i, end ) )
        i = end
        code_start = end

    if code_start < len( text ):
        segments.append( ( "code", code_start, len( text ) ) )
    return segments

########################################################################################################################


def CodeOnly( text ):
    """The text with every comment and the inside of every string blanked out, keeping the length and the line
    breaks, so positions in it are positions in the text."""
    pieces = []
    for kind, start, end in Segments( text ):
        piece = text[ start:end ]
        if kind == "comment":
            piece = re.sub( r"[^\n]", " ", piece )
        elif kind == "string" and len( piece ) >= 2:
            piece = '"' + re.sub( r"[^\n]", " ", piece[ 1:-1 ] ) + '"'
        pieces.append( piece )
    return "".join( pieces )

########################################################################################################################


def TopLevelStatements( code ):
    """The ( start, end ) of each statement in the code that isn't inside a module or other block: up to a
    semicolon, or up to the brace that closes a block such as a module's body."""
    statements = []
    depth = 0
    start = None
    for i, char in enumerate( code ):
        if start is None:
            if char.isspace():
                continue
            start = i

        if char in "([{":
            depth += 1
        elif char in ")]}":
            depth -= 1
            if char == "}" and depth == 0:
                statements.append( ( start, i + 1 ) )
                start = None
        elif char == ";" and depth == 0:
            statements.append( ( start, i + 1 ) )
            start = None
    return statements

########################################################################################################################


def Definitions( text ):
    """The top level module and function definitions in the text, as ( kind, name, start, end ), the start moved
    back over any comment lines just above the definition."""
    code = CodeOnly( text )
    definitions = []
    for start, end in TopLevelStatements( code ):
        match = DEFINITION_PATTERN.match( code, start )
        if not match:
            continue

        # take the comment lines right above it too
        line_start = text.rfind( "\n", 0, start ) + 1
        while line_start > 0:
            above_start = text.rfind( "\n", 0, line_start - 1 ) + 1
            if not text[ above_start:line_start ].strip().startswith( "//" ):
                break
            line_start = above_start

        definitions.append( ( match.group( 1 ), match.group( 2 ), line_start, end ) )
    return definitions

########################################################################################################################


def TopLevelAssignments( text ):
    """The variables the text sets at its top level, as ( name, start, end ) of each assignment, in order."""
    code = CodeOnly( text )
    assignments = []
    for start, end in TopLevelStatements( code ):
        match = ASSIGNMENT_PATTERN.match( code, start )
        if match and code[ start:end ].rstrip().endswith( ";" ):
            assignments.append( ( match.group( 1 ), start, end ) )
    return assignments

########################################################################################################################


def Identifiers( text ):
    """The names the code in the text mentions."""
    return set( IDENTIFIER_PATTERN.findall( CodeOnly( text ) ) )

########################################################################################################################


class Combiner:
    """Pulls a model's included and used files into its text, and collects the assets they load."""

    def __init__( self, model_path ):
        self.model_path = model_path.resolve()

        # each file pulled in so far, and whether it came in with include or use (or inside a used file)
        self.pulled_in = {}
        self.inside_use = 0

        # what's been copied over from used files: definitions by ( kind, name ), variables' assignments as text,
        # and how many times each of those variables is set by them
        self.copied_definitions = set()
        self.copied_assignments = set()
        self.used_variables = {}

        self.assets = {}
        self.asset_names = set()

    ####################################################################################################################

    def AssetName( self, path ):
        """The name an asset is copied over as, numbered if another asset already has it."""
        if path not in self.assets:
            name = SOURCE_PREFIX + path.name
            number = 2
            while name in self.asset_names:
                name = "%s%s-%d%s" % ( SOURCE_PREFIX, path.stem, number, path.suffix )
                number += 1
            self.assets[ path ] = name
            self.asset_names.add( name )
        return self.assets[ path ]

    ####################################################################################################################

    def RenameAssets( self, text, path ):
        """Points every string naming an asset at its copied over name."""
        pieces = []
        for kind, start, end in Segments( text ):
            piece = text[ start:end ]
            if kind == "string" and len( piece ) > 2 and "\n" not in piece:
                value = piece[ 1:-1 ]
                for base in ( path.parent, self.model_path.parent ):
                    candidate = base / value
                    if candidate.suffix.lower() in ASSET_EXTENSIONS and candidate.is_file():
                        piece = '"%s"' % self.AssetName( candidate.resolve() )
                        break
            pieces.append( piece )
        return "".join( pieces )

    ####################################################################################################################

    def Combine( self, path ):
        """The file's text with its assets renamed and its includes and uses pulled in."""
        self.pulled_in.setdefault( path, "include" )
        text = self.RenameAssets( path.read_text(), path )

        # in order, so a file pulled in twice lands where it's first pulled in
        pieces = []
        last_end = 0
        for match in INCLUDE_PATTERN.finditer( CodeOnly( text ) ):
            kind, name = match.groups()
            pieces += [ text[ last_end:match.start() ], self.PullIn( kind, name, path ) ]
            last_end = match.end()
        return "".join( pieces + [ text[ last_end: ] ] )

    ####################################################################################################################

    def PullIn( self, kind, name, including_path ):
        """What an include or use line is replaced with."""
        found = FindFile( name, including_path )
        if found.suffix.lower() in FONT_EXTENSIONS:
            return "use <%s>" % self.AssetName( found )

        label = self.Label( found )
        if found in self.pulled_in:
            if kind == "include" and not self.inside_use and self.pulled_in[ found ] == "use":
                # it was used before, so only its definitions and the variables they read came in; now it's
                # included, so the rest comes in here
                self.pulled_in[ found ] = "include"
                text = self.WithoutCopied( self.Combine( found ).strip( "\n" ) )
                label += ", the rest of it"
            else:
                return "// %s <%s>: already pulled in above" % ( kind, label )
        elif kind == "use":
            self.pulled_in[ found ] = "use"
            self.inside_use += 1
            text = self.UsedDefinitions( self.Combine( found ).strip( "\n" ) )
            self.inside_use -= 1
        else:
            self.pulled_in[ found ] = "use" if self.inside_use else "include"
            text = self.Combine( found ).strip( "\n" )

        divider = "// " + "-" * 97
        return "\n".join( [
            divider,
            "// %s <%s>" % ( kind, label ),
            divider,
            "",
            text,
            "",
            divider,
            "// end of %s" % label,
            divider ] )

    ####################################################################################################################

    def UsedDefinitions( self, text ):
        """The module and function definitions from a used file's text, which is all use brings in, along with the
        file's own top level variables they read (and the ones those read), which they can see from where they
        are."""
        found = Definitions( text )
        definitions = "\n\n".join( text[ start:end ] for _, _, start, end in found )
        self.copied_definitions |= { ( kind, name ) for kind, name, _, _ in found }

        assignments = TopLevelAssignments( text )
        needed = set()
        pending = Identifiers( definitions )
        while pending:
            name = pending.pop()
            if name in needed:
                continue
            statements = [ text[ start:end ] for assigned, start, end in assignments if assigned == name ]
            if statements:
                needed.add( name )
                self.used_variables[ name ] = self.used_variables.get( name, 0 ) + len( statements )
                for statement in statements:
                    pending |= Identifiers( statement )

        copied = [ text[ start:end ] for name, start, end in assignments if name in needed ]
        self.copied_assignments |= set( copied )
        variables = "\n".join( copied )
        return variables + "\n\n" + definitions if variables else definitions

    ####################################################################################################################

    def WithoutCopied( self, text ):
        """The text without the definitions and assignments already copied over from it when it was used."""
        drop = [ ( start, end ) for kind, name, start, end in Definitions( text )
            if ( kind, name ) in self.copied_definitions ]
        drop += [ ( start, end ) for _, start, end in TopLevelAssignments( text )
            if text[ start:end ] in self.copied_assignments ]

        for start, end in sorted( drop, reverse = True ):
            text = text[ :start ] + text[ end: ]
        return text

    ####################################################################################################################

    def Label( self, path ):
        """How a pulled in file is named in the marker comments: relative to the model, or to its library."""
        for base in [ self.model_path.parent ] + LibraryDirs():
            try:
                return str( path.relative_to( base.resolve() ) )
            except ValueError:
                pass
        return path.name

########################################################################################################################


def CheckDuplicates( text, used_variables ):
    """Stops if the combined text defines the same module or function twice, or sets a variable copied over from a
    used file somewhere else too, which would change it for both."""
    seen = set()
    duplicates = set()
    for kind, name, _, _ in Definitions( text ):
        if ( kind, name ) in seen:
            duplicates.add( "%s %s" % ( kind, name ) )
        seen.add( ( kind, name ) )
    for name, _, _ in TopLevelAssignments( text ):
        if name in used_variables:
            used_variables[ name ] -= 1
            if used_variables[ name ] < 0:
                duplicates.add( "variable %s" % name )

    if duplicates:
        Fail( "more than one file defines: %s" % ", ".join( sorted( duplicates ) ) )

########################################################################################################################


def PrepareOutputDir( output_dir ):
    """Empties the output folder, or makes it, and puts its .gitignore in."""
    if output_dir.exists():
        if not output_dir.is_dir():
            Fail( "%s is in the way, and isn't a folder" % output_dir )
        for entry in output_dir.iterdir():
            if entry.is_dir() and not entry.is_symlink():
                shutil.rmtree( entry )
            else:
                entry.unlink()
    else:
        output_dir.mkdir()
    ( output_dir / ".gitignore" ).write_text( GITIGNORE_TEXT )

########################################################################################################################


def RenderModes( text ):
    modes = []
    for mode in RENDER_MODE_PATTERN.findall( text ):
        if mode not in modes:
            modes.append( mode )
    return modes or [ None ]

########################################################################################################################


def Messages( openscad, path, mode ):
    """The warnings and errors from running OpenSCAD on a file in one render mode, with a CSG export, which runs all
    the code but doesn't build the geometry. Returns them as compared (without file names and line numbers, which differ
    between the two files) and as printed."""
    with tempfile.TemporaryDirectory() as temp_dir:
        command = [ openscad, "-o", str( Path( temp_dir ) / "check.csg" ) ]
        if mode:
            command += [ "-D", 'render_mode="%s"' % mode ]
        result = subprocess.run( command + [ path.name ], capture_output = True, text = True, cwd = path.parent )

    messages = [ line for line in result.stderr.splitlines() if line.startswith( ( "WARNING", "ERROR" ) ) ]
    if result.returncode != 0 and not messages:
        messages = [ "ERROR: OpenSCAD exited with %d" % result.returncode ]
    return [ re.sub( r'(in file|line) [^,)]*', "", message ) for message in messages ], messages

########################################################################################################################


def Check( openscad, model_path, combined_path ):
    """Runs both files in every render mode, and stops if the combined one says anything the model doesn't."""
    for mode in RenderModes( model_path.read_text() ):
        original, _ = Messages( openscad, model_path, mode )
        combined, printed = Messages( openscad, combined_path, mode )
        new = [ printed[ i ] for i, message in enumerate( combined ) if message not in original ]
        label = mode or "(no render modes)"
        if new:
            Fail( "the combined file has problems the model doesn't, in %s:\n    %s" % ( label, "\n    ".join( new ) ) )
        print( "    %s: ok" % label )

########################################################################################################################


def main():
    parser = argparse.ArgumentParser(
        description = "Combine a model and everything it pulls in into one .scad, with its assets, to share it" )
    parser.add_argument( "model", help = "path to the .scad file, e.g. blucifer.scad" )
    parser.add_argument(
        "--no-check", action = "store_true", help = "don't run OpenSCAD on the combined file to check it" )
    args = parser.parse_args()

    model_path = Path( args.model )
    if not model_path.is_file():
        Fail( "file not found: %s" % model_path )
    if model_path.suffix != ".scad":
        Fail( "not an OpenSCAD file: %s" % model_path )

    combiner = Combiner( model_path )
    text = combiner.Combine( combiner.model_path )
    CheckDuplicates( text, dict( combiner.used_variables ) )

    output_dir = combiner.model_path.parent / OUTPUT_DIR_NAME
    combined_path = output_dir / ( SOURCE_PREFIX + model_path.name )
    header = "// %s, with everything it includes or uses combined into this one file by combiner.py\n\n" % (
        model_path.name )

    PrepareOutputDir( output_dir )
    combined_path.write_text( header + text )
    print( "wrote %s" % combined_path )
    for source, name in combiner.assets.items():
        shutil.copy2( source, output_dir / name )
        print( "copied %s -> %s" % ( source, name ) )

    if not args.no_check:
        print( "checking with OpenSCAD..." )
        Check( FindOpenscad( ReadConfig() ), combiner.model_path, combined_path )

    print( "done: %s" % output_dir )

########################################################################################################################


if __name__ == "__main__":
    main()
