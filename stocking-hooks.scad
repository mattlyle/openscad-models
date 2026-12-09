include <modules/utils.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

railing_d = 19.2;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print";

// the build script passes in the real version when it renders, so leave this as a placeholder
BUILD_SCRIPT_VERSION = "vXX";

// the hook prints flat, so its width is z
hook_z = 15;

wall_width = 5;

// gap around the railing so the hook drops on and lifts off easily
railing_clearance = 0.5;

// inside diameter of the stocking hook
stocking_hook_d = 10;

// straight section between the two hooks
shank_y = 30;

// straight tail past the half circle so the hook can't roll off the railing
railing_lip_y = 6;

// straight tail past the half circle so the stocking loop can't slide off
stocking_tip_y = 6;

railing_preview_z = 40;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

// both arcs are measured to the middle of the wall
railing_hook_r = railing_d / 2 + railing_clearance + wall_width / 2;
stocking_hook_r = stocking_hook_d / 2 + wall_width / 2;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    StockingHook();

    translate([
        railing_hook_r,
        shank_y + railing_clearance,
        hook_z / 2 - railing_preview_z / 2
        ])
        PreviewRailing();
}
else if( render_mode == "print" )
{
    StockingHook();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the middle of the shank runs up the y axis from 0 to shank_y; the railing hook curls over to +x
// at the top and the stocking hook curls under to -x at the bottom
module StockingHook()
{
    // shank
    translate([
        -wall_width / 2,
        0,
        0
        ])
        cube([ wall_width, shank_y, hook_z ]);

    // railing hook
    translate([
        railing_hook_r,
        shank_y,
        0
        ])
        _Arc(
            r = railing_hook_r,
            start_angle = 0,
            sweep_angle = 180
            );

    // railing lip
    translate([
        railing_hook_r * 2,
        shank_y,
        0
        ])
        _Tail( tail_y = -railing_lip_y );

    // stocking hook
    translate([
        -stocking_hook_r,
        0,
        0
        ])
        _Arc(
            r = stocking_hook_r,
            start_angle = 180,
            sweep_angle = 180
            );

    // stocking tip
    translate([
        -stocking_hook_r * 2,
        0,
        0
        ])
        _Tail( tail_y = stocking_tip_y );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module PreviewRailing()
{
    % cylinder(
        d = railing_d,
        h = railing_preview_z
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// an arc of wall centred on the origin, r measured to the middle of the wall
module _Arc( r, start_angle, sweep_angle )
{
    rotate([ 0, 0, start_angle ])
        rotate_extrude( angle = sweep_angle )
            translate([
                r - wall_width / 2,
                0
                ])
                square([ wall_width, hook_z ]);
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a straight run of wall from the origin up (or down, for a negative tail_y), with a rounded end
module _Tail( tail_y )
{
    translate([
        -wall_width / 2,
        min( tail_y, 0 ),
        0
        ])
        cube([ wall_width, abs( tail_y ), hook_z ]);

    translate([
        0,
        tail_y,
        0
        ])
        cylinder(
            d = wall_width,
            h = hook_z
            );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
