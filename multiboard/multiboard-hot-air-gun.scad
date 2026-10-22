include <../modules/utils.scad>
include <../modules/multiboard.scad>
include <../modules/elliptical-prism.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

hot_air_gun_cup_x = 43.7;
hot_air_gun_cup_y = 45.2;
hot_air_gun_cup_z = 52.0;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print";

back_cells_x = 6;
back_cells_z = 4;

// the gap between the back of the cup and the face of the multiboard back
hot_air_gun_cup_offset_y = 10.0;

wall_width = 2.0;

// THIS IS AUTO UPDATED BY THE BUILD SCRIPT - DO NOT EDIT
BUILD_SCRIPT_VERSION = "v0";

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

back_x = back_cells_x * multiboard_cell_size;
back_z = back_cells_z * multiboard_cell_size;

// a wall around the cup on the left, right and front, and the offset gap behind it
cup_bin_size_vector = [
    hot_air_gun_cup_x + wall_width * 2,
    wall_width + hot_air_gun_cup_y + hot_air_gun_cup_offset_y,
    wall_width + hot_air_gun_cup_z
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
        HotAirGunHolder();
}
else if( render_mode == "print" )
{
    HotAirGunHolder();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module HotAirGunHolder()
{
    // the back plate is drawn flat, so tip it up to stand behind the bin, with its face
    // against the back of the bin and the board out at the far y
    translate([ 0, cup_bin_size_vector.y + multiboard_connector_back_z, 0 ])
        rotate([ 90, 0, 0 ])
            MultiboardConnectorBackAlt( back_x, back_z );

    _HotAirGunCupBin();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the bin on the left of the back, with the oval cup cut down into it, stopping at the floor
module _HotAirGunCupBin()
{
    difference()
    {
        RoundedCube(
            cup_bin_size_vector.x,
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
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
