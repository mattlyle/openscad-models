include <modules/utils.scad>
include <modules/text-label.scad>
include <modules/rounded-cube.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

// AC Infinity MULTIFAN S3 (AI-MPF120A), 5V USB, with a silicone foot on each corner of both faces
fan_x = 120.0;
fan_foot_spacing_x = 105.0;

// across the feet, and front to back including both sets of feet
fan_with_feet_x = 130.0;
fan_with_feet_z = 40.7;

fan_foot_r = 25.0 / 2;
fan_foot_z = 3.1;

// TODO: measure the guard opening, this is the usual size for a 120mm fan
fan_opening_r = 116.0 / 2;

fan_blade_count = 7;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-front";
// render_mode = "print-back";

// the build script passes in the real version when it renders, so leave this as a placeholder
BUILD_SCRIPT_VERSION = "vXX";

// the version is engraved into the inside of the wall that is at the bottom when the fan stands up
version_label_font = "Liberation Sans:style=Bold";
version_label_font_size = 6;
version_label_depth = 0.6;
version_label_area_x = 30;
version_label_area_y = 10;

// radial gap around each foot inside its cup
foot_cup_clearance = 0.5;
foot_cup_wall_width = 1.6;

// how much the feet get squashed in total when the two halves are closed
foot_squeeze_z = 0.5;

// gap between the feet and the side walls
enclosure_clearance = 0.5;

enclosure_wall_width = 2.4;
enclosure_plate_z = 2.4;
// the top corners along the back and the front's straight part are rounded, seen from the front, to
// carry on from the mouth's rounded top corners; the bottom ones stay sharp, where the base meets.
// the back's plate edges are rounded the same, and so are the back corners of the base's flat top,
// so the two meet
enclosure_top_corner_r = 5.0;

// the back screws to the front through a flange on its left and right sides. the flange runs the
// full depth of the back, and the screw heads are sunk in from the plate side so they're hidden.
// sized around an M3 socket head cap screw (ISO 4762: 5.5 across the head, 3.0 tall)
screw_head_d = 5.5;
screw_head_clearance = 0.5;
screw_clearance_d = 3.4;

// how much of the flange is left under each screw head, at the end that meets the front
flange_z = 4.0;

// the screws thread straight into pilot holes in the front; for heat-set inserts, use the
// insert's hole size and length instead
screw_length_z = 16.0;
screw_pilot_d = 2.5;
screw_tip_clearance_z = 1.0;

// how far the shroud's mouth reaches past the enclosure on each side, and how far it sticks out
shroud_flare_x = 35.0;
shroud_z = 60.0;

// the mouth's top corners are rounded, seen from the front; the bottom ones stay sharp, where the
// base meets them
shroud_mouth_top_corner_r = 20.0;
shroud_wall_width = 2.4;

// the front stands on a base. its footprint on the table is a rectangle as wide as the shroud's
// mouth, running from the mouth to this far past the back
base_past_back_z = 50.0;

// the base's back corners are rounded, seen from above, where they meet the table; at the flat top
// they're rounded by enclosure_top_corner_r, to meet the back, so the rounding widens as it goes
// down
base_back_corner_r = 20.0;

// preview layout. animated, the exploded view closes up over the first half of $t and comes
// apart over the second; View > Animate with FPS 10 and Steps 20 takes 2 seconds there and back
preview_explode_z = 30;
preview_spacing_x = 20;

fan_preview_color = [ 0.2, 0.2, 0.2 ];
fan_blade_preview_color = [ 0.45, 0.45, 0.45 ];
foot_preview_color = [ 0.6, 0.6, 0.6, 0.8 ];
front_preview_color = "SteelBlue";
back_preview_color = "LightSteelBlue";

// the blades are only there to make the preview read as a fan, so these are rough
fan_hub_preview_r = 40.0 / 2;
fan_blade_preview_gap = 1.5;
fan_blade_preview_thickness = 1.5;
fan_blade_preview_z = 22.0;

// how far the blade tip curves back from its root, seen from the front
fan_blade_preview_sweep = 35;

// how far each blade turns front to back; this is the pitch that scoops the air
fan_blade_preview_twist = 45;

fan_blade_preview_steps = 16;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

assert(
    abs( fan_foot_spacing_x + fan_foot_r * 2 - fan_with_feet_x ) < 1,
    "fan_foot_spacing_x and fan_foot_r don't add up to fan_with_feet_x"
    );

fan_body_z = fan_with_feet_z - fan_foot_z * 2;
fan_foot_offset_x = fan_foot_spacing_x / 2;

foot_cup_r = fan_foot_r + foot_cup_clearance;

enclosure_x = fan_with_feet_x + ( enclosure_clearance + enclosure_wall_width ) * 2;

// each half covers the plate plus half the (squeezed) fan, so the halves meet at the fan's middle
enclosure_half_z = enclosure_plate_z + ( fan_with_feet_z - foot_squeeze_z ) / 2;
echo( "enclosure_x", enclosure_x, "enclosure_half_z", enclosure_half_z );

// room for the screw head plus a wall on either side of it
flange_x = screw_head_d + ( screw_head_clearance + enclosure_wall_width ) * 2;

flange_outside_x = enclosure_x / 2 + flange_x;
echo( "flange_x", flange_x );

assert( flange_z < enclosure_half_z, "flange_z leaves no room for the screw heads" );
assert( screw_length_z > flange_z, "the screws are too short to reach the front" );

// how far each pilot hole goes into the front, from where the halves meet
screw_pilot_z = screw_length_z - flange_z + screw_tip_clearance_z;

// in the middle of each flange, the same distance in from the top and bottom as from the side
screw_location_list = [
    for( x = [ -1, 1 ] * ( flange_outside_x - flange_x / 2 ) )
        for( y = [ -1, 1 ] * ( enclosure_x / 2 - flange_x / 2 ) )
            [ x, y ]
    ];

// halfway up the side walls, above the plate
version_label_z = enclosure_plate_z + ( enclosure_half_z - enclosure_plate_z ) / 2;

shroud_x = enclosure_x + shroud_flare_x * 2;

// the funnel prints mouth-down, so its steepest overhang is where an inside corner of the mouth
// runs up to the round opening
shroud_overhang_angle = atan(
    (
        ( shroud_x / 2 - shroud_wall_width ) * sqrt( 2 )
        - fan_opening_r
    )
    / shroud_z
    );
echo( "shroud_x", shroud_x, "shroud_overhang_angle", shroud_overhang_angle );

// the base's footprint, from the mouth to past the back
base_z = shroud_z + enclosure_half_z * 2 + base_past_back_z;
echo( "base_z", base_z );

assert(
    enclosure_top_corner_r <= enclosure_half_z * 2 && base_back_corner_r <= base_z,
    "the base's back corners are rounded more than the base is long"
    );

// points along each rounded corner, after the first; a quarter of $fn, like a cylinder's
corner_steps = ceil( $fn / 4 );

assert(
    fan_opening_r < fan_foot_offset_x * sqrt( 2 ) - foot_cup_r,
    "the air opening cuts into the foot cups"
    );

fan_foot_location_list = [
    for( x = [ -fan_foot_offset_x, fan_foot_offset_x ] )
        for( y = [ -fan_foot_offset_x, fan_foot_offset_x ] )
            [ x, y ]
    ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    // exploded stack, built up z the way the halves print (back half, fan, front half flipped),
    // then stood upright with the front facing -y. closed up, the feet overlap the cups by
    // foot_squeeze_z, which is how much they get squashed
    explode_z = preview_explode_z * abs( 1 - $t * 2 );
    fan_preview_z = enclosure_plate_z + explode_z;
    front_preview_z = shroud_z + enclosure_half_z * 2 + explode_z * 2;

    translate([ 0, 0, shroud_x / 2 ])
        rotate([ 90, 0, 0 ])
        {
            color( back_preview_color )
                FanEnclosureBack();

            translate([ 0, 0, fan_preview_z ])
                FanPreview();

            color( front_preview_color )
                translate([ 0, 0, front_preview_z ])
                    rotate([ 180, 0, 0 ])
                        FanEnclosureFront();
        }

    // each half on its own, as it prints
    color( front_preview_color )
        translate([ shroud_x + preview_spacing_x, 0, 0 ])
            FanEnclosureFront();

    color( back_preview_color )
        translate([ shroud_x * 1.5 + flange_outside_x + preview_spacing_x * 2, 0, 0 ])
            FanEnclosureBack();
}
else if( render_mode == "print-front" )
{
    FanEnclosureFront();
}
else if( render_mode == "print-back" )
{
    FanEnclosureBack();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the intake side: a flared shroud with the enclosure half on top of it; prints mouth-down

module FanEnclosureFront()
{
    difference()
    {
        union()
        {
            _ShroudOutside();

            _Base();
        }

        translate([ 0, 0, shroud_z ])
            _FanEnclosureHalfCutouts();

        // pilot holes for the screws, down from the end that meets the back
        for( location = screw_location_list )
            translate([ location.x, location.y, shroud_z + enclosure_half_z - screw_pilot_z ])
                cylinder( d = screw_pilot_d, h = screw_pilot_z + DIFFERENCE_CLEARANCE );

        // the front is flipped in the assembly, so its +y wall is the one at the bottom
        translate([
            0,
            enclosure_x / 2 - enclosure_wall_width + version_label_depth,
            shroud_z + version_label_z
            ])
            rotate([ 90, 0, 0 ])
                _VersionLabel( version_label_depth + DIFFERENCE_CLEARANCE );

        // the funnel, from the mouth up to the fan's round opening
        hull()
        {
            translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                linear_extrude( height = DIFFERENCE_CLEARANCE )
                    polygon( _TopRoundedOutline(
                        x = shroud_x / 2 - shroud_wall_width,
                        y = shroud_x / 2 - shroud_wall_width,
                        top_r = shroud_mouth_top_corner_r - shroud_wall_width
                        ) );

            translate([ 0, 0, shroud_z ])
                cylinder( r = fan_opening_r, h = DIFFERENCE_CLEARANCE );
        }
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the exhaust side, with the flanges it screws to the front through; the filter slot will be
// added here

module FanEnclosureBack()
{
    difference()
    {
        _FanEnclosureHalfOutside( x = flange_outside_x * 2 );
        _FanEnclosureHalfCutouts();

        // screws go in from the plate side, with the heads sunk in
        for( location = screw_location_list )
            translate([ location.x, location.y, -DIFFERENCE_CLEARANCE ])
            {
                cylinder( d = screw_clearance_d, h = enclosure_half_z + DIFFERENCE_CLEARANCE * 2 );

                cylinder(
                    d = screw_head_d + screw_head_clearance * 2,
                    h = enclosure_half_z - flange_z + DIFFERENCE_CLEARANCE
                    );
            }

        // the -y wall is at the bottom in the assembly; turned to read from inside the half
        translate([
            0,
            -enclosure_x / 2 + enclosure_wall_width - version_label_depth,
            version_label_z
            ])
            rotate([ 90, 0, 180 ])
                _VersionLabel( version_label_depth + DIFFERENCE_CLEARANCE );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the fan with its 8 feet, sitting on z = 0, centered on x/y

module FanPreview()
{
    color( foot_preview_color )
        for( location = fan_foot_location_list )
        {
            translate([ location.x, location.y, 0 ])
                cylinder( r = fan_foot_r, h = fan_foot_z );

            translate([ location.x, location.y, fan_foot_z + fan_body_z ])
                cylinder( r = fan_foot_r, h = fan_foot_z );
        }

    color( fan_preview_color )
        translate([ 0, 0, fan_foot_z ])
            difference()
            {
                translate([ -fan_x / 2, -fan_x / 2, 0 ])
                    cube([ fan_x, fan_x, fan_body_z ]);

                translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                    cylinder( r = fan_opening_r, h = fan_body_z + DIFFERENCE_CLEARANCE * 2 );
            }

    color( fan_blade_preview_color )
        translate([ 0, 0, fan_foot_z ])
        {
            cylinder( r = fan_hub_preview_r, h = fan_body_z );

            for( i = [ 0 : fan_blade_count - 1 ] )
                rotate([ 0, 0, i * 360 / fan_blade_count ])
                    translate([ 0, 0, ( fan_body_z - fan_blade_preview_z ) / 2 ])
                        linear_extrude(
                            height = fan_blade_preview_z,
                            twist = fan_blade_preview_twist,
                            slices = fan_blade_preview_steps
                            )
                            _FanBladePreviewProfile();
        }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// a thin strip from the hub to the tip that curves back as it goes out; twisting it as it is
// extruded turns it into a pitched blade

function _FanBladePreviewAngle( r ) =
    fan_blade_preview_sweep
    * pow( ( r - fan_hub_preview_r ) / ( fan_opening_r - fan_hub_preview_r ), 2 );

module _FanBladePreviewProfile()
{
    // start a little inside the hub so the blade joins it
    root_r = fan_hub_preview_r - fan_blade_preview_thickness;
    tip_r = fan_opening_r - fan_blade_preview_gap;

    r_list = [
        for( i = [ 0 : fan_blade_preview_steps ] )
            root_r + ( tip_r - root_r ) * i / fan_blade_preview_steps
        ];

    // half the strip's thickness, as an angle at radius r
    function HalfThicknessAngle( r ) = fan_blade_preview_thickness / 2 / r * 180 / PI;

    leading_edge_list = [
        for( r = r_list )
            let( angle = _FanBladePreviewAngle( r ) + HalfThicknessAngle( r ) )
                [ r * cos( angle ), r * sin( angle ) ]
        ];

    trailing_edge_list = [
        for( r = Reverse( r_list ) )
            let( angle = _FanBladePreviewAngle( r ) - HalfThicknessAngle( r ) )
                [ r * cos( angle ), r * sin( angle ) ]
        ];

    polygon( concat( leading_edge_list, trailing_edge_list ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// each enclosure half is a plate with an air opening, a cup for each foot, and side walls up to
// the fan's middle; centered on x/y with the plate on z = 0. the outside and the cutouts are
// separate so the outside can be shaped before anything is cut; the back passes a wider x to take
// in its flanges. the back isn't flipped over in the assembly like the front is, so its top is
// +y. rounded along the top and around the plate, to meet the front's straight part and the base;
// sharp along the bottom, where it sits on the base, and at the end that meets the front

module _FanEnclosureHalfOutside( x = enclosure_x )
{
    translate([ -x / 2, -enclosure_x / 2, 0 ])
        RoundedCube(
            x = x,
            y = enclosure_x,
            z = enclosure_half_z,
            r = enclosure_top_corner_r,
            round_top = false,
            round_front = false
            );
}

module _FanEnclosureHalfCutouts()
{
    // the inside, leaving a ring standing around each foot
    difference()
    {
        translate([
            -enclosure_x / 2 + enclosure_wall_width,
            -enclosure_x / 2 + enclosure_wall_width,
            enclosure_plate_z
            ])
            cube([
                enclosure_x - enclosure_wall_width * 2,
                enclosure_x - enclosure_wall_width * 2,
                enclosure_half_z - enclosure_plate_z + DIFFERENCE_CLEARANCE
                ]);

        for( location = fan_foot_location_list )
            translate([ location.x, location.y, enclosure_plate_z - DIFFERENCE_CLEARANCE ])
                difference()
                {
                    cylinder(
                        r = foot_cup_r + foot_cup_wall_width,
                        h = fan_foot_z + DIFFERENCE_CLEARANCE
                        );

                    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                        cylinder( r = foot_cup_r, h = fan_foot_z + DIFFERENCE_CLEARANCE * 3 );
                }
    }

    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
        cylinder( r = fan_opening_r, h = enclosure_plate_z + DIFFERENCE_CLEARANCE * 2 );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the outside of the shroud and the front's enclosure half, before anything is cut out: the
// square mouth, tapering to the size of the back (flanges included) at shroud_z, then straight to
// where it meets the back

module _ShroudOutside()
{
    // the mouth, where the taper ends, and where it meets the back: the same outline at each, so
    // their points match one to one
    outline_list = [
        [ _TopRoundedOutline(
            x = shroud_x / 2,
            y = shroud_x / 2,
            top_r = shroud_mouth_top_corner_r
            ), 0 ],
        for( z = [ shroud_z, shroud_z + enclosure_half_z ] )
            [ _TopRoundedOutline(
                x = flange_outside_x,
                y = enclosure_x / 2,
                top_r = enclosure_top_corner_r
                ), z ]
        ];
    count = len( outline_list[ 0 ][ 0 ] );

    polyhedron(
        points = [
            for( outline = outline_list )
                for( point = outline[ 0 ] )
                    [ point.x, point.y, outline[ 1 ] ]
            ],
        faces = concat(
            [ [ for( i = [ 0 : count - 1 ] ) i ] ],                         // mouth
            [ [ for( i = [ count - 1 : -1 : 0 ] ) count * 2 + i ] ],    // meets the back

            // the taper, then the straight part: two triangles between each pair of points and
            // the next
            [
                for( level = [ 0 : 1 ] )
                    for( i = [ 0 : count - 1 ] )
                        let(
                            next = ( i + 1 ) % count,
                            from = count * level,
                            to = count * ( level + 1 )
                            )
                            each [
                                [ to + i, to + next, from + next ],
                                [ to + i, from + next, from + i ]
                                ]
                ]
            )
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// a rectangle x and y out from the middle each way: the top left corner's arc, the top right
// corner's arc, then the sharp bottom right and bottom left corners. the top is -y, away from the
// table. every outline has the same number of points, so they can be joined one to one

function _TopRoundedOutline( x, y, top_r ) = concat(
    [
        for( i = [ 0 : corner_steps ] )
            let( angle = 180 + 90 * i / corner_steps )
                [ -x + top_r + top_r * cos( angle ), -y + top_r + top_r * sin( angle ) ]
        ],
    [
        for( i = [ 0 : corner_steps ] )
            let( angle = 270 + 90 * i / corner_steps )
                [ x - top_r + top_r * cos( angle ), -y + top_r + top_r * sin( angle ) ]
        ],
    [ [ x, y ], [ -x, y ] ]
    );

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the base the front stands on, in the front's print orientation: its footprint on the table
// (+y, since the front is flipped in the assembly) runs from the mouth to past the back, and its
// flat top sits under the fan section and the back, as wide as the flanges. from the side it's a
// trapezoid, sloping up from the mouth to the top, and down again past the back

module _Base()
{
    table_y = shroud_x / 2;
    top_y = enclosure_x / 2;

    // each outline goes front left, front right, around the back right corner from the right side
    // to the back, then around the back left corner from the back to the left side
    function Outline( x, from_z, to_z, back_r ) = concat(
        [ [ -x, from_z ], [ x, from_z ] ],
        [
            for( i = [ 0 : corner_steps ] )
                let( angle = 90 * i / corner_steps )
                    [ x - back_r + back_r * cos( angle ), to_z - back_r + back_r * sin( angle ) ]
            ],
        [
            for( i = [ 0 : corner_steps ] )
                let( angle = 90 + 90 * i / corner_steps )
                    [ -x + back_r + back_r * cos( angle ), to_z - back_r + back_r * sin( angle ) ]
            ]
        );

    footprint_list = Outline( shroud_x / 2, 0, base_z, base_back_corner_r );
    top_list = Outline(
        flange_outside_x,
        shroud_z,
        shroud_z + enclosure_half_z * 2,
        enclosure_top_corner_r
        );
    count = len( footprint_list );

    polyhedron(
        // the footprint's points first, then the flat top's, matched one to one
        points = concat(
            [ for( point = footprint_list ) [ point.x, table_y, point.y ] ],
            [ for( point = top_list ) [ point.x, top_y, point.y ] ]
            ),
        faces = concat(
            [ [ for( i = [ 0 : count - 1 ] ) i ] ],                         // footprint
            [ [ for( i = [ count - 1 : -1 : 0 ] ) count + i ] ],            // flat top

            // around the sides, two triangles between each pair of points and the next
            [
                for( i = [ 0 : count - 1 ] )
                    let( next = ( i + 1 ) % count )
                        each [
                            [ count + i, count + next, next ],
                            [ count + i, next, i ]
                            ]
                ]
            )
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the version the build script passes in, centered on the origin

module _VersionLabel( depth )
{
    translate([ -version_label_area_x / 2, -version_label_area_y / 2, 0 ])
        CenteredTextLabel(
            BUILD_SCRIPT_VERSION,
            centered_in_area_x = version_label_area_x,
            centered_in_area_y = version_label_area_y,
            depth = depth,
            font_size = version_label_font_size,
            font = version_label_font,
            color = undef
            );
}


////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
