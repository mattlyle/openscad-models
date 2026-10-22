include <../modules/gridfinity-base.scad>

include <../modules/rounded-cube.scad>
include <../modules/triangular-prism.scad>
include <../modules/utils.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

multimeter_main_body_x = 92.0;
multimeter_main_body_y = 43.0;
multimeter_main_body_z = 195.0;

multimeter_main_body_back_z = 115.0;
multimeter_main_body_front_z = 55.0;
multimeter_main_body_front_sides_x = 11.0;
multimeter_main_body_angle = 15.0;

multimeter_probe_tip_r = 2.1 / 2;
multimeter_probe_tip_length = 16;

multimeter_probe_handle_r = 10.1 / 2;
multimeter_probe_handle_length = 19.0;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-bin";

cup_x = 4; // in grid cells
cup_y = 2; // in grid cells
cup_z = 1;

multimeter_back_clearance = 1.5;
multimeter_back_sides_width = 2.0;

multimeter_probe_offset_x = 10;
multimeter_probe_1_offset_y = 14;
multimeter_probe_2_offset_y = 36;
multimeter_probe_clearance = 1.0;

// the cord hook post in the back left corner
cord_post_x = 10.0;
cord_post_y = 10.0;

// measured from the bottom of the bin
cord_post_z = 150.0;

// the arm leans forward off the post to form a V, and its tip ends level with the top of the post
cord_hook_angle = 45;
cord_hook_length = 40.0;

// the open bin in the right most cell, measured from its floor up to the open top
side_bin_inside_z = 90.0;
side_bin_wall_width = 2.0;

// preview color for the parts added back onto the holder
holder_supports_color = [ 0.4, 0, 0 ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

base_x = CalculateGridfinitySize( cup_x );
base_y = CalculateGridfinitySize( cup_y );

holder_z = cup_z * 42.0;

side_bin_x = CalculateGridfinitySize( 1 );
side_bin_floor_z = GRIDFINITY_BASE_Z + GRIDFINITY_BASE_Z_SUGGESTED_CLEARANCE;

back_width = multimeter_main_body_x
    + multimeter_back_sides_width * 2
    + multimeter_back_clearance * 2;
back_depth = multimeter_main_body_y
    + multimeter_back_sides_width * 2
    + multimeter_back_clearance * 2;

multimeter_main_body_offset_x = 25;

// the holder tilts forward, so push it back until the front edge of its bottom is flush with the
// front of the bin
multimeter_main_body_offset_y = ( back_depth - multimeter_back_sides_width )
    * cos( multimeter_main_body_angle )
    + multimeter_back_sides_width * sin( multimeter_main_body_angle )
    - multimeter_main_body_y;

offset_z = GRIDFINITY_BASE_Z + GRIDFINITY_BASE_Z_SUGGESTED_CLEARANCE + multimeter_back_sides_width;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    MultimeterHolder();
}
else if( render_mode == "print-bin" )
{
    MultimeterHolder();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

// if( render_mode == "preview" )
// {
//     % translate([ multimeter_main_body_offset_x, multimeter_main_body_offset_y, offset_z + multimeter_main_body_y * sin( multimeter_main_body_angle ) ])
//         rotate([ -multimeter_main_body_angle, 0, 0 ])
//             MultimeterBody();
// }

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module MultimeterHolder()
{
    render()
    {
        difference()
        {
            union()
            {
                GridfinityBase(
                    cup_x,
                    cup_y,
                    holder_z - GRIDFINITY_BASE_Z,
                    round_top = true,
                    center = false
                    );

                // the side bin's walls carry on up above the rest of the bin
                translate([ base_x - side_bin_x, 0, GRIDFINITY_BASE_Z ])
                    RoundedCube(
                        x = side_bin_x,
                        y = base_y,
                        z = side_bin_floor_z + side_bin_inside_z - GRIDFINITY_BASE_Z,
                        r = GRIDFINITY_ROUNDING_R,
                        round_top = false,
                        round_bottom = false
                        );
            }

            // empty out the side bin
            translate([
                base_x - side_bin_x + side_bin_wall_width,
                side_bin_wall_width,
                side_bin_floor_z
                ])
                RoundedCube(
                    x = side_bin_x - side_bin_wall_width * 2,
                    y = base_y - side_bin_wall_width * 2,
                    z = side_bin_inside_z + DIFFERENCE_CLEARANCE,
                    r = GRIDFINITY_ROUNDING_R - side_bin_wall_width,
                    round_top = false
                    );

            // remove the section for the main body
            translate([ multimeter_main_body_offset_x - multimeter_back_sides_width - multimeter_back_clearance, multimeter_main_body_offset_y - multimeter_back_clearance * 2 - multimeter_back_sides_width, offset_z + back_depth * sin( multimeter_main_body_angle ) - multimeter_back_sides_width ])
                rotate([ -multimeter_main_body_angle, 0, 0 ])
                    cube([ back_width, back_depth, multimeter_main_body_z ]);

            // remove the front too
            translate([ multimeter_main_body_offset_x - multimeter_back_sides_width - multimeter_back_clearance, 0, offset_z + back_depth * sin( multimeter_main_body_angle ) ])
                cube([ back_width, back_depth, multimeter_main_body_front_z ]);

            // remove the probe 1
            translate([ multimeter_probe_offset_x, multimeter_probe_1_offset_y, holder_z - multimeter_probe_handle_length ])
                cylinder( h = multimeter_probe_handle_length, r = multimeter_probe_handle_r + multimeter_probe_clearance, $fn = 24 );
            translate([ multimeter_probe_offset_x, multimeter_probe_1_offset_y, holder_z - multimeter_probe_handle_length - multimeter_probe_tip_length ])
                cylinder( h = multimeter_probe_tip_length, r = multimeter_probe_tip_r + multimeter_probe_clearance, $fn = 24 );

            // remove the probe 2
            translate([ multimeter_probe_offset_x, multimeter_probe_2_offset_y, holder_z - multimeter_probe_handle_length ])
                cylinder( h = multimeter_probe_handle_length, r = multimeter_probe_handle_r + multimeter_probe_clearance, $fn = 24 );
            translate([ multimeter_probe_offset_x, multimeter_probe_2_offset_y, holder_z - multimeter_probe_handle_length - multimeter_probe_tip_length ])
                cylinder( h = multimeter_probe_tip_length, r = multimeter_probe_tip_r + multimeter_probe_clearance, $fn = 24 );
        }
    }

    _CordHookPost();

    // now add all the other parts back

    color( holder_supports_color )
    {
        translate([ multimeter_main_body_offset_x - multimeter_back_sides_width - multimeter_back_clearance, multimeter_main_body_offset_y + multimeter_main_body_y, offset_z ])
        {
            rotate([ -multimeter_main_body_angle, 0, 0 ])
            {
                // back
                cube([ back_width, multimeter_back_sides_width, multimeter_main_body_back_z ]);

                // left side - bottom
                translate([ 0, -back_depth + multimeter_back_sides_width, 0 ])
                    cube([ multimeter_back_sides_width, back_depth, multimeter_main_body_front_z ]);

                // left side - top
                translate([ multimeter_back_sides_width, 0, multimeter_main_body_front_z ])
                    rotate([ 0, 0, 180 ])
                        TriangularPrism( multimeter_back_sides_width, back_depth - multimeter_back_sides_width, multimeter_main_body_back_z - multimeter_main_body_front_z );

                // right side - bottom
                translate([ back_width - multimeter_back_sides_width, -back_depth + multimeter_back_sides_width, 0 ])
                    cube([ multimeter_back_sides_width, back_depth, multimeter_main_body_front_z ]);

                // right side - top
                translate([ back_width, 0, multimeter_main_body_front_z ])
                    rotate([ 0, 0, 180 ])
                        TriangularPrism( multimeter_back_sides_width, back_depth - multimeter_back_sides_width, multimeter_main_body_back_z - multimeter_main_body_front_z );

                // bottom
                translate([ 0, -back_depth + multimeter_back_sides_width, -multimeter_back_sides_width ])
                    cube([ back_width, back_depth, multimeter_back_sides_width ]);

                // front left
                translate([ 0, -back_depth + multimeter_back_sides_width, 0 ])
                    cube([ multimeter_main_body_front_sides_x + multimeter_back_sides_width + multimeter_back_clearance, multimeter_back_sides_width, multimeter_main_body_front_z ]);

                // front right
                translate([ back_width - multimeter_main_body_front_sides_x - multimeter_back_sides_width - multimeter_back_clearance, -back_depth + multimeter_back_sides_width, 0 ])
                    cube([ multimeter_main_body_front_sides_x + multimeter_back_sides_width + multimeter_back_clearance, multimeter_back_sides_width, multimeter_main_body_front_z ]);
            }
        }
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module _CordHookPost()
{
    // how far the arm's highest point rises above its pivot: the top back corner of the tilted bar,
    // which is a rounded corner, so measure to its corner sphere's center and add the radius
    arm_rise_z = ( cord_hook_length - GRIDFINITY_ROUNDING_R ) * cos( cord_hook_angle )
        + ( cord_post_y / 2 - GRIDFINITY_ROUNDING_R ) * sin( cord_hook_angle )
        + GRIDFINITY_ROUNDING_R;

    // shares the bin's back left corner, so the bin's walls carry on straight up
    translate([ 0, base_y - cord_post_y, GRIDFINITY_BASE_Z ])
    {
        RoundedCube(
            x = cord_post_x,
            y = cord_post_y,
            z = cord_post_z - GRIDFINITY_BASE_Z,
            r = GRIDFINITY_ROUNDING_R,
            round_bottom = false
            );

        // pivot the arm on the post's center line, low enough that its tip ends level with the top
        translate([ 0, cord_post_y / 2, cord_post_z - GRIDFINITY_BASE_Z - arm_rise_z ])
            rotate([ cord_hook_angle, 0, 0 ])
                translate([ 0, -cord_post_y / 2, 0 ])
                    RoundedCube(
                        x = cord_post_x,
                        y = cord_post_y,
                        z = cord_hook_length,
                        r = GRIDFINITY_ROUNDING_R
                        );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// module MultimeterBody()
// {
//     cube([ multimeter_main_body_x, multimeter_main_body_y, multimeter_main_body_z ]);
// }

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// module MultimeterProbe()
// {
// }

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
