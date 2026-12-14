////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

include <utils.scad>
include <pie-slice-prism.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module CordClip( inner_r, wall_thickness, length, show_preview = true )
{
    outer_r = inner_r + wall_thickness;
    cutout_angle = 100;

    difference()
    {
        union()
        {
            // outer cylinder
            translate([ 0, 0, outer_r ])
                rotate([ -90, 0, 0 ])
                    cylinder( r = outer_r, h = length );

            // bottom
            translate([ -outer_r, 0, 0 ])
                cube([ outer_r * 2, length, outer_r ]);
        }

        // cut out inner cylinder
        translate([ 0, length + DIFFERENCE_CLEARANCE, outer_r ])
            rotate([ 90, 0, 0 ])
                cylinder( r = inner_r, h = length + DIFFERENCE_CLEARANCE * 2 );

        // cut out the top
        translate([ 0, length + DIFFERENCE_CLEARANCE, outer_r ])
            rotate([ 90, -( 180 - cutout_angle ) / 2, 0 ])
                PieSlicePrism(
                    outer_r * 2,
                    length + DIFFERENCE_CLEARANCE * 2,
                    cutout_angle
                    );
    }

    if( show_preview )
    {
        preview_length = length * 8;

        % translate([ 0, preview_length / 2, outer_r ])
            rotate([ 90, 0, 0 ])
                cylinder( r = inner_r, h = preview_length );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a small L-shaped hook that pins a flat cord down against the surface it stands on. the cord runs
// along y, centered on x, and is pressed in sideways under the arm. the post stands on the +x side.
// the arm can be tilted up from the post by arm_angle, so its underside isn't a flat overhang, and
// can be thinner than the post with arm_thickness
module CordHook(
    cord_width,
    cord_z,
    wall_thickness,
    length,
    show_preview = true,
    clearance = 0.2,
    arm_extra = 0,
    arm_angle = 0,
    arm_thickness = undef
    )
{
    inner_x = cord_width / 2 + clearance;
    arm_z = cord_z + clearance;
    arm_t = is_undef( arm_thickness ) ? wall_thickness : arm_thickness;
    arm_tip_x = -inner_x - arm_extra;
    arm_tip_rise = ( inner_x - arm_tip_x ) * tan( arm_angle );

    // post
    translate([ inner_x, 0, 0 ])
        cube([ wall_thickness, length, arm_z + arm_t ]);

    // arm, reaching across the whole cord, and arm_extra past it, rising from the post by arm_angle
    translate([ 0, length, 0 ])
        rotate([ 90, 0, 0 ])
            linear_extrude( height = length )
                polygon([
                    [ inner_x + wall_thickness, arm_z ],
                    [ inner_x, arm_z ],
                    [ arm_tip_x, arm_z + arm_tip_rise ],
                    [ arm_tip_x, arm_z + arm_tip_rise + arm_t ],
                    [ inner_x + wall_thickness, arm_z + arm_t ]
                    ]);

    if( show_preview )
        _CordPreview( cord_width, cord_z, length, length / 2 );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// two hooks along the cord, the second turned around so the cord can't slip out of either side
module CordHookPair(
    cord_width,
    cord_z,
    wall_thickness,
    length,
    spacing,
    show_preview = true,
    clearance = 0.2,
    arm_extra = 0,
    arm_angle = 0
    )
{
    CordHook( cord_width, cord_z, wall_thickness, length, false, clearance, arm_extra, arm_angle );

    translate([ 0, length + spacing + length / 2, 0 ])
        rotate([ 0, 0, 180 ])
            translate([ 0, -length / 2, 0 ])
                CordHook(
                    cord_width,
                    cord_z,
                    wall_thickness,
                    length,
                    false,
                    clearance,
                    arm_extra,
                    arm_angle
                    );

    if( show_preview )
        _CordPreview( cord_width, cord_z, length * 2 + spacing, ( length * 2 + spacing ) / 2 );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// ghost of the cord, an ellipse in section, much longer than the hooks it passes through
module _CordPreview( cord_width, cord_z, hooks_length, center_y )
{
    preview_length = hooks_length * 4;

    % translate([ 0, center_y + preview_length / 2, cord_z / 2 ])
        rotate([ 90, 0, 0 ])
            scale([ cord_width / 2, cord_z / 2, 1 ])
                cylinder( r = 1, h = preview_length );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
