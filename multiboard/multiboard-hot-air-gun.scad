include <../modules/utils.scad>
include <../modules/multiboard.scad>
include <../modules/elliptical-prism.scad>
include <../modules/text-label.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

hot_air_gun_cup_x = 43.7;
hot_air_gun_cup_y = 45.2;
hot_air_gun_cup_z = 52.0;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-holder";
// render_mode = "print-text";
// render_mode = "print-3mf";

holder_color = "white";
label_color = "black";

back_cells_z = 4;

// connector slots up the back, by cell: one from 3 down to 2, and one from 1 out the bottom
back_connector_row_setup_list = [ [ 3, 2 ], [ 1 ] ];

// the gap between the back of the cup and the face of the multiboard back
hot_air_gun_cup_offset_y = 10.0;

wall_width = 2.0;

square_bin_x = 50.0;

divider_x = 3.0;

// the divider rises above the bins, as a fraction of the back's height
divider_z_fraction = 0.8;

label_text_line_1 = "Hot Air";
label_text_line_2 = "Gun";
label_font = "DejaVu Sans:style=Bold";
label_font_size = 16;
label_depth = 0.4;

version_label_font = "Liberation Sans:style=Bold";
version_label_font_size = 5;
version_label_depth = 0.4;

// THIS IS AUTO UPDATED BY THE BUILD SCRIPT - DO NOT EDIT
BUILD_SCRIPT_VERSION = "v0";

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

back_z = back_cells_z * multiboard_cell_size;

// a wall around the cup on the left, right and front, and the offset gap behind it
cup_bin_size_vector = [
    hot_air_gun_cup_x + wall_width * 2,
    wall_width + hot_air_gun_cup_y + hot_air_gun_cup_offset_y,
    wall_width + hot_air_gun_cup_z
    ];

// the divider runs the full depth of the bins, back to the board
divider_y = cup_bin_size_vector.y;
divider_z = back_z * divider_z_fraction;

// the square bin sits on the right of the divider, as deep and as tall as the cup bin
square_bin_offset_x = cup_bin_size_vector.x + divider_x;
square_bin_size_vector = [
    square_bin_x,
    cup_bin_size_vector.y,
    cup_bin_size_vector.z
    ];

// the shared front the label is centered on, across both bins and the divider between them
front_x = square_bin_offset_x + square_bin_size_vector.x;

// the back is as wide as the bins, and takes as many cells as fit across it
back_x = front_x;

// the version sits on top of the cup bin, centered in the gap between the cup and the back
version_label_area_y = hot_air_gun_cup_offset_y;
version_label_center_vector = [
    cup_bin_size_vector.x / 2,
    wall_width + hot_air_gun_cup_y + version_label_area_y / 2
    ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    // the board stands behind the holder, so tip it up too
    translate([
        0,
        cup_bin_size_vector.y + multiboard_connector_back_z + multiboard_cell_height,
        0
        ])
        rotate([ 90, 0, 0 ])
            color( workroom_multiboard_color )
                MultiboardMockUpTile( 12, 4 );

    translate([ multiboard_cell_size - MultiboardConnectorBackAltXOffset( back_x ), 0, 0 ])
    {
        HotAirGunHolder();

        HotAirGunLabel();
    }
}
else if( render_mode == "print-holder" )
{
    HotAirGunHolder();
}
else if( render_mode == "print-text" )
{
    HotAirGunLabel();
}
else if( render_mode == "print-3mf" )
{
    color( holder_color )
        HotAirGunHolder();

    color( label_color )
        HotAirGunLabel();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module HotAirGunHolder()
{
    difference()
    {
        union()
        {
            // the back plate is drawn flat, so tip it up to stand behind the bins, with its face
            // against the back of the bins and the board out at the far y
            translate([ 0, cup_bin_size_vector.y + multiboard_connector_back_z, 0 ])
                rotate([ 90, 0, 0 ])
                    MultiboardConnectorBackAlt2( back_x, back_z, back_connector_row_setup_list );

            _HotAirGunBins();

            // the divider starts down inside the bins' rounded top edge, so it runs straight
            // down into the front instead of leaving a notch over the rounding
            translate([
                cup_bin_size_vector.x,
                0,
                cup_bin_size_vector.z - multiboard_corner_rounding_r
                ])
                _HotAirGunDivider();
        }

        // remove the inset text
        HotAirGunLabel( is_cutout = true );

        // engrave the version into the top of the cup bin
        translate([
            version_label_center_vector.x,
            version_label_center_vector.y,
            cup_bin_size_vector.z - version_label_depth
            ])
            _VersionLabel();
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the label sitting in its recess on the shared front
//
// the cut version stands proud of the face so it has no coplanar surface to fight with, and
// is only ever subtracted so it has no use for a color; the printed one sits flush in the recess
module HotAirGunLabel( is_cutout = false )
{
    // the text is drawn flat, so tip it onto the front face; it extrudes back out of the
    // holder, so both versions start at the bottom of the recess and the cut eats the extra
    translate([ 0, label_depth, 0 ])
        rotate([ 90, 0, 0 ])
            MultilineTextLabel(
                [ label_text_line_1, label_text_line_2 ],
                centered_in_area_x = front_x,
                centered_in_area_y = cup_bin_size_vector.z,
                depth = is_cutout ? label_depth + DIFFERENCE_CLEARANCE : label_depth,
                font_size = label_font_size,
                font = label_font,
                color = is_cutout ? undef : label_color
                );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// centered on the origin, standing proud of the top so the cut has no coplanar surface
module _VersionLabel()
{
    translate([
        -cup_bin_size_vector.x / 2,
        -version_label_area_y / 2,
        0
        ])
        CenteredTextLabel(
            BUILD_SCRIPT_VERSION,
            centered_in_area_x = cup_bin_size_vector.x,
            centered_in_area_y = version_label_area_y,
            depth = version_label_depth + DIFFERENCE_CLEARANCE,
            font_size = version_label_font_size,
            font = version_label_font,
            color = undef
            );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// both bins drawn as one block, so the front has no seams for the label to cross; the cup on
// the left and the square bin on the right are cut down into it, stopping at the floor
module _HotAirGunBins()
{
    difference()
    {
        RoundedCube(
            front_x,
            cup_bin_size_vector.y,
            cup_bin_size_vector.z,
            r = multiboard_corner_rounding_r,
            round_back = false
            );

        translate([
            wall_width + hot_air_gun_cup_x / 2,
            wall_width + hot_air_gun_cup_y / 2,
            wall_width
            ])
            EllipticalPrism(
                hot_air_gun_cup_x,
                hot_air_gun_cup_y,
                hot_air_gun_cup_z + DIFFERENCE_CLEARANCE
                );

        translate([ square_bin_offset_x + wall_width, wall_width, wall_width ])
            cube([
                square_bin_size_vector.x - wall_width * 2,
                square_bin_size_vector.y - wall_width * 2,
                square_bin_size_vector.z - wall_width + DIFFERENCE_CLEARANCE
                ]);
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the part of the thin wall between the two bins that stands up above them
module _HotAirGunDivider()
{
    RoundedCube(
        divider_x,
        divider_y,
        divider_z - ( cup_bin_size_vector.z - multiboard_corner_rounding_r ),
        r = multiboard_corner_rounding_r,
        round_bottom = false,
        round_back = false
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
