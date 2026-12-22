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

// the fan's USB cable
cable_d = 3.4;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-front";
// render_mode = "print-back";
// render_mode = "preview-cutaway";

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

// the mouth's corners are rounded, seen from the front, and so are the footprint's front corners,
// seen from below: the same amount at the mouth, so the two meet, fading out this far back. the
// shroud's side and the base's side fan in from those rounded corners to the sharp corner where
// the taper ends
shroud_mouth_corner_r = 20.0;
shroud_corner_blend_z = 30.0;
shroud_wall_width = 2.4;

// the front stands on a base. its footprint on the table is a rectangle as wide as the shroud's
// mouth, running from the mouth to this far past the back
base_past_back_z = 50.0;

// the base's back corners are rounded, seen from above, where they meet the table; at the flat top
// they're rounded by enclosure_top_corner_r, to meet the back, so the rounding widens as it goes
// down
base_back_corner_r = 20.0;

// the cable comes out of the fan beside its left foot (seen from the front), at the back, and
// goes down through the floor into the base, running in from the left side wall, the whole way
// from the plate to the end that meets the back, around the foot's cup. it's big enough for the
// plug to go through. the spare is coiled in a pocket that hollows out the base, leaving walls and
// a floor over the table. the front prints mouth-down, so the base stands on its side; the pocket
// follows the base's own slopes, so it prints without supports
cable_hole_x = 40.0;
cable_floor_y = 2.4;
cable_pocket_wall_width = 2.4;

// the cable leaves the pocket through a hole in the floor, in the middle, big enough for the plug
// to go through, then a slot just big enough for the cable runs from it out the back along the
// table, so all that shows is the cable. the front prints mouth-down, so the hole's back end
// narrows to the slot at 45 degrees instead of ending square, with its tip this far from the back
cable_plug_hole_x = 23.0;
cable_plug_hole_z = 30.0;
cable_plug_hole_back_z = 15.0;
cable_slot_clearance = 0.5;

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
        - ( shroud_mouth_corner_r - shroud_wall_width ) * ( sqrt( 2 ) - 1 )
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
    shroud_corner_blend_z > 0 && shroud_corner_blend_z < shroud_z,
    "the footprint corners' rounding has to fade out along the shroud's taper"
    );

assert(
    fan_opening_r < fan_foot_offset_x * sqrt( 2 ) - foot_cup_r,
    "the air opening cuts into the foot cups"
    );

assert(
    enclosure_x / 2 - enclosure_wall_width - cable_hole_x > version_label_area_x / 2,
    "the cable hole cuts into the version label"
    );

// the pocket's walls come in square to the base's sides, so the outlines it's built from come in
// more than the walls are thick: most of all where the base slopes the most, at the front, which
// leaves the other walls a bit thicker
cable_pocket_inset = cable_pocket_wall_width
    * sqrt( pow( shroud_z, 2 ) + pow( shroud_x / 2 - enclosure_x / 2, 2 ) )
    / ( shroud_x / 2 - enclosure_x / 2 );

assert(
    shroud_z >= base_past_back_z && shroud_z >= shroud_x / 2 - flange_outside_x,
    "the front isn't the base's steepest slope any more, so cable_pocket_inset is too small"
    );

cable_slot_size = cable_d + cable_slot_clearance * 2;

// the plug hole's tip has to come out under the pocket: where the pocket's back wall meets the
// floor, the base's back slope has come in by the floor's thickness
assert(
    cable_plug_hole_back_z
        > cable_pocket_inset
            + cable_floor_y * base_past_back_z / ( shroud_x / 2 - enclosure_x / 2 ),
    "the cable's plug hole is past the back of the pocket"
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
else if( render_mode == "preview-cutaway" )
{
    // the front standing on the table, with its left half cut away to show inside the base
    color( front_preview_color )
        translate([ 0, 0, shroud_x / 2 ])
            rotate([ -90, 0, 0 ])
                difference()
                {
                    FanEnclosureFront();

                    translate([ -shroud_x, -shroud_x, -DIFFERENCE_CLEARANCE ])
                        cube([ shroud_x, shroud_x * 2, base_z + DIFFERENCE_CLEARANCE * 2 ]);
                }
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
            _BottomCorners();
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

        _CableHole();
        _CablePocket();
        _CableExit();

        // the funnel, from the mouth up to the fan's round opening
        hull()
        {
            translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                linear_extrude( height = DIFFERENCE_CLEARANCE )
                    offset( r = shroud_mouth_corner_r - shroud_wall_width )
                        square(
                            shroud_x - shroud_mouth_corner_r * 2,
                            center = true
                            );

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

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the outside of the shroud and the front's enclosure half, before anything is cut out: the
// rounded mouth, tapering to the size of the back (flanges included) at shroud_z, then straight
// to where it meets the back. the top corners' arcs taper to smaller arcs; the bottom corners' arcs
// fan in to the sharp corner at the end of the taper, where the base meets the shroud

module _ShroudOutside()
{
    mouth_list = _ShroudMouth();
    joint_list = _TopRoundedOutline(
        x = flange_outside_x,
        y = enclosure_x / 2,
        top_r = enclosure_top_corner_r
        );
    mouth_count = len( mouth_list );
    joint_count = len( joint_list );
    arc_count = corner_steps + 1;

    // which point at the end of the taper each mouth point goes to: the top arcs one to one, then
    // each bottom arc to its sharp corner
    taper_map_list = [
        for( i = [ 0 : mouth_count - 1 ] )
            i < arc_count * 2 ? i : arc_count * 2 + floor( i / arc_count ) - 2
        ];

    polyhedron(
        points = concat(
            [ for( point = mouth_list ) [ point.x, point.y, 0 ] ],
            [
                for( z = [ shroud_z, shroud_z + enclosure_half_z ] )
                    for( point = joint_list )
                        [ point.x, point.y, z ]
                ]
            ),
        faces = concat(
            [ [ for( i = [ 0 : mouth_count - 1 ] ) i ] ],    // mouth

            // where it meets the back
            [ [ for( i = [ joint_count - 1 : -1 : 0 ] ) mouth_count + joint_count + i ] ],

            _SideFaces( 0, mouth_count, taper_map_list ),
            _SideFaces(
                mouth_count,
                mouth_count + joint_count,
                [ for( i = [ 0 : joint_count - 1 ] ) i ]
                )
            )
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the base the front stands on, in the front's print orientation: its footprint on the table
// (+y, since the front is flipped in the assembly) runs from the mouth to past the back, and its
// flat top sits under the fan section and the back, as wide as the flanges. from the side it's a
// trapezoid, sloping up from the mouth to the top, and down again past the back. the footprint's
// corners are rounded; the flat top's back corners are rounded, and its front corners are sharp,
// where the shroud's bottom corners fan in to them too

module _Base()
{
    table_y = shroud_x / 2;
    top_y = enclosure_x / 2;
    arc_count = corner_steps + 1;

    footprint_list = _BaseFootprint();
    top_list = _BaseTop();
    footprint_count = len( footprint_list );
    top_count = len( top_list );

    // which point of the flat top each footprint point goes to: each front arc to its sharp
    // corner, then the back arcs one to one
    top_map_list = [
        for( i = [ 0 : footprint_count - 1 ] )
            i < arc_count * 2 ? floor( i / arc_count ) : i - arc_count * 2 + 2
        ];

    // the front face would lie exactly on the shroud's bottom face, and two faces touching like
    // that don't merge cleanly (the slicer sees the leftover as non-manifold edges), so it peaks
    // up into the shroud instead, to a point in its middle where the taper ends
    front_list = [
        footprint_count,                // the flat top's front left corner
        footprint_count + 1,            // and its front right corner
        arc_count,                      // the footprint's front edge, right
        arc_count - 1                   // and left
        ];
    peak = footprint_count + top_count;

    polyhedron(
        points = concat(
            [ for( point = footprint_list ) [ point.x, table_y, point.y ] ],
            [ for( point = top_list ) [ point.x, top_y, point.y ] ],
            [ [ 0, 0, shroud_z ] ]
            ),
        faces = concat(
            [ [ for( i = [ 0 : footprint_count - 1 ] ) i ] ],                        // footprint
            [ [ for( i = [ top_count - 1 : -1 : 0 ] ) footprint_count + i ] ],       // flat top
            [
                for( face = _SideFaces( 0, footprint_count, top_map_list ) )
                    if( len([ for( i = face ) if( len( search( i, front_list ) ) == 0 ) i ]) > 0 )
                        face
                ],
            [ for( i = [ 0 : 3 ] ) [ front_list[ i ], front_list[ ( i + 1 ) % 4 ], peak ] ]
            )
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// where the cable goes down from the fan into the base, in the front's print orientation (+y is
// the table)

module _CableHole()
{
    wall_inside_x = enclosure_x / 2 - enclosure_wall_width;
    floor_inside_y = enclosure_x / 2 - enclosure_wall_width;
    hole_bottom_y = shroud_x / 2 - cable_floor_y;
    plate_top_z = shroud_z + enclosure_plate_z;
    joint_z = shroud_z + enclosure_half_z;

    // it starts a wall's width back inside the enclosure half, which is open there anyway: started
    // right at the wall, its edge cut a sliver off the foot cup's ring where that meets the wall
    difference()
    {
        translate([
            -wall_inside_x,
            floor_inside_y - enclosure_wall_width,
            plate_top_z
            ])
            cube([
                cable_hole_x,
                hole_bottom_y - floor_inside_y + enclosure_wall_width,
                joint_z - plate_top_z + DIFFERENCE_CLEARANCE
                ]);

        // the cup for the fan's foot beside it stays whole; placed the way the enclosure half's
        // cutouts place it, so the two match exactly
        translate([ 0, 0, shroud_z ])
            for( location = fan_foot_location_list )
                translate([ location.x, location.y, enclosure_plate_z - DIFFERENCE_CLEARANCE ])
                    cylinder(
                        r = foot_cup_r + foot_cup_wall_width,
                        h = fan_foot_z + DIFFERENCE_CLEARANCE
                        );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the pocket for the spare cable, in the front's print orientation (+y is the table): the base,
// its outlines brought in, cut off above the floor and below a wall under the flat top. the base
// is the hull of its footprint and its flat top, so this is too

module _CablePocket()
{
    table_y = shroud_x / 2;
    top_y = enclosure_x / 2;

    intersection()
    {
        hull()
        {
            _OutlineAtY( top_y )
                offset( delta = -cable_pocket_inset )
                    polygon( _BaseTop() );

            _OutlineAtY( table_y )
                offset( delta = -cable_pocket_inset )
                    polygon( _BaseFootprint() );
        }

        translate([ -shroud_x / 2, top_y + cable_pocket_wall_width, 0 ])
            cube([
                shroud_x,
                table_y - cable_floor_y - top_y - cable_pocket_wall_width,
                base_z
                ]);
    }
}

// a thin slab of a 2D outline in [ x, z ], at this y
module _OutlineAtY( y )
{
    translate([ 0, y, 0 ])
        rotate([ 90, 0, 0 ])
            linear_extrude( height = DIFFERENCE_CLEARANCE )
                children();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// where the cable leaves the pocket, in the front's print orientation (+y is the table): the plug
// hole through the floor, and the slot from it out the back, rounded over the cable

module _CableExit()
{
    table_y = shroud_x / 2;
    tip_z = base_z - cable_plug_hole_back_z;
    narrowing_z = ( cable_plug_hole_x - cable_d ) / 2;
    square_end_z = tip_z - narrowing_z;

    // the plug hole, as [ x, z ], through the floor. its tip, as wide as the cable, ends just
    // inside the slot, so their sides don't meet edge to edge
    translate([ 0, table_y + DIFFERENCE_CLEARANCE, 0 ])
        rotate([ 90, 0, 0 ])
            linear_extrude( height = cable_floor_y + DIFFERENCE_CLEARANCE * 2 )
                polygon([
                    [ -cable_plug_hole_x / 2, square_end_z - cable_plug_hole_z ],
                    [ cable_plug_hole_x / 2, square_end_z - cable_plug_hole_z ],
                    [ cable_plug_hole_x / 2, square_end_z ],
                    [ cable_d / 2, tip_z + DIFFERENCE_CLEARANCE ],
                    [ -cable_d / 2, tip_z + DIFFERENCE_CLEARANCE ],
                    [ -cable_plug_hole_x / 2, square_end_z ]
                    ]);

    // the slot, as [ x, y ]: straight up from the table to halfway, then a half circle
    translate([ 0, 0, tip_z - DIFFERENCE_CLEARANCE ])
        linear_extrude( height = cable_plug_hole_back_z + DIFFERENCE_CLEARANCE * 2 )
        {
            translate([ -cable_slot_size / 2, table_y - cable_slot_size / 2 ])
                square([ cable_slot_size, cable_slot_size / 2 + DIFFERENCE_CLEARANCE ]);

            translate([ 0, table_y - cable_slot_size / 2 ])
                circle( d = cable_slot_size );
        }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the bottom corners of the mouth, where the shroud's bottom arc and the footprint's front arc
// meet. on their own the shroud's side and the base's side fan in from those arcs to where the
// taper ends, and fold into each other along a line; this fills the fold in with a rounded
// corner: arcs from each point on the mouth's arc around the mouth's bottom edge to the matching
// point on the footprint's arc, and straight lines from where the taper ends to the first of
// those arcs, which curves from the shroud's side to the base's side. the shroud's and the base's
// fans close it off on the inside

module _BottomCorners()
{
    mouth_x = shroud_x / 2;
    r = shroud_mouth_corner_r;
    n = corner_steps;

    // a cubic bezier with its middle control points this far from the ends, towards the corner,
    // is a close match for a quarter circle
    circle_k = 4 * ( sqrt( 2 ) - 1 ) / 3;

    function Bezier( a, b, c, d, t ) =
        a * pow( 1 - t, 3 ) + b * 3 * t * pow( 1 - t, 2 ) + c * 3 * pow( t, 2 ) * ( 1 - t )
        + d * pow( t, 3 );

    mouth_list = _ShroudMouth();
    footprint_list = _BaseFootprint();
    arc_count = n + 1;

    // the arcs, from the mouth's side and the footprint's side (i = 0) to where the mouth's arc
    // and the footprint's arc meet (i = n, left out, since that arc is a single point). their
    // ends are the shroud's and the base's own points, so the faces that meet theirs match
    // exactly; both sides are built here rather than mirrored, for the same reason
    function ArcList( mouth_arc_list, footprint_arc_list ) = [
        for( i = [ 0 : n - 1 ] )
            let(
                from = [ mouth_arc_list[ i ].x, mouth_arc_list[ i ].y, 0 ],
                to = [ footprint_arc_list[ i ].x, mouth_x, footprint_arc_list[ i ].y ],
                edge = [ from.x, mouth_x, 0 ]
                )
                [
                    for( j = [ 0 : n ] )
                        Bezier(
                            from,
                            from + ( edge - from ) * circle_k,
                            to + ( edge - to ) * circle_k,
                            to,
                            j / n
                            )
                    ]
        ];

    // the bottom right and bottom left arcs of the mouth, and the front right and front left
    // arcs of the footprint, each from the side to where they meet
    right_arc_list = ArcList(
        [ for( i = [ 0 : n ] ) mouth_list[ arc_count * 2 + i ] ],
        [ for( i = [ 0 : n ] ) footprint_list[ arc_count + n - i ] ]
        );
    left_arc_list = ArcList(
        [ for( i = [ 0 : n ] ) mouth_list[ arc_count * 3 + n - i ] ],
        [ for( i = [ 0 : n ] ) footprint_list[ i ] ]
        );

    // the points: where the taper ends, each arc's, then where the arcs end up
    taper_end = 0;
    function Arc( i, j ) = 1 + i * ( n + 1 ) + j;
    arcs_end = Arc( n, 0 );

    corner_faces = concat(
        // between the arcs
        [
            for( i = [ 0 : n - 2 ] )
                for( j = [ 0 : n - 1 ] )
                    each [
                        [ Arc( i, j ), Arc( i, j + 1 ), Arc( i + 1, j + 1 ) ],
                        [ Arc( i, j ), Arc( i + 1, j + 1 ), Arc( i + 1, j ) ]
                        ]
            ],
        [ for( j = [ 0 : n - 1 ] ) [ Arc( n - 1, j ), Arc( n - 1, j + 1 ), arcs_end ] ],

        // the straight lines from where the taper ends to the first arc
        [ for( j = [ 0 : n - 1 ] ) [ taper_end, Arc( 0, j + 1 ), Arc( 0, j ) ] ],

        // on the inside, the shroud's fan to the mouth's arc and the base's fan to the
        // footprint's arc
        [ for( i = [ 0 : n - 2 ] ) [ taper_end, Arc( i, 0 ), Arc( i + 1, 0 ) ] ],
        [ [ taper_end, Arc( n - 1, 0 ), arcs_end ] ],
        [ for( i = [ 0 : n - 2 ] ) [ taper_end, Arc( i + 1, n ), Arc( i, n ) ] ],
        [ [ taper_end, arcs_end, Arc( n - 1, n ) ] ]
        );

    module Corner( side_x, arc_list, faces )
    {
        polyhedron(
            points = concat(
                [ [ side_x * flange_outside_x, enclosure_x / 2, shroud_z ] ],
                [ for( arc = arc_list ) each arc ],
                [ [ side_x * ( mouth_x - r ), mouth_x, 0 ] ]
                ),
            faces = faces
            );
    }

    // the left side is a mirror image, so its faces turn the other way
    Corner( 1, right_arc_list, corner_faces );
    Corner( -1, left_arc_list, [ for( face = corner_faces ) [ face[ 2 ], face[ 1 ], face[ 0 ] ] ] );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the shroud's mouth, as [ x, y ], all four corners rounded: top left, top right, bottom right,
// bottom left

function _ShroudMouth() =
    let( mouth_x = shroud_x / 2, r = shroud_mouth_corner_r )
    concat(
        _CornerArc( [ -mouth_x + r, -mouth_x + r ], r, r, 180 ),
        _CornerArc( [ mouth_x - r, -mouth_x + r ], r, r, 270 ),
        _CornerArc( [ mouth_x - r, mouth_x - r ], r, r, 0 ),
        _CornerArc( [ -mouth_x + r, mouth_x - r ], r, r, 90 )
        );

// the base's footprint on the table and its flat top, as [ x, z ]: each runs the front left corner
// from the left side to the front, the front right corner from the front to the right side, then
// the back right corner and the back left corner. the footprint's front corners are a quarter
// ellipse, rounded as much as the mouth across and shroud_corner_blend_z back

function _BaseFootprint() =
    let( mouth_x = shroud_x / 2 )
    concat(
        _CornerArc(
            [ -mouth_x + shroud_mouth_corner_r, shroud_corner_blend_z ],
            shroud_mouth_corner_r,
            shroud_corner_blend_z,
            180
            ),
        _CornerArc(
            [ mouth_x - shroud_mouth_corner_r, shroud_corner_blend_z ],
            shroud_mouth_corner_r,
            shroud_corner_blend_z,
            270
            ),
        _CornerArc(
            [ mouth_x - base_back_corner_r, base_z - base_back_corner_r ],
            base_back_corner_r,
            base_back_corner_r,
            0
            ),
        _CornerArc(
            [ -mouth_x + base_back_corner_r, base_z - base_back_corner_r ],
            base_back_corner_r,
            base_back_corner_r,
            90
            )
        );

function _BaseTop() =
    let( top_back_z = shroud_z + enclosure_half_z * 2 - enclosure_top_corner_r )
    concat(
        [ [ -flange_outside_x, shroud_z ], [ flange_outside_x, shroud_z ] ],
        _CornerArc(
            [ flange_outside_x - enclosure_top_corner_r, top_back_z ],
            enclosure_top_corner_r,
            enclosure_top_corner_r,
            0
            ),
        _CornerArc(
            [ -flange_outside_x + enclosure_top_corner_r, top_back_z ],
            enclosure_top_corner_r,
            enclosure_top_corner_r,
            90
            )
        );

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the faces between two outlines of a polyhedron, the lower one's points from `from` on and the
// upper one's from `to` on: map_list says which upper point each lower point goes to, in order
// around. two triangles between each pair of lower points and the upper points they go to, or one
// triangle where they go to the same upper point, so an arc can fan in to a corner

function _SideFaces( from, to, map_list ) =
    let( count = len( map_list ) )
        [
            for( i = [ 0 : count - 1 ] )
                let( next = ( i + 1 ) % count, a = map_list[ i ], b = map_list[ next ] )
                    each(
                        a == b
                            ? [ [ to + a, from + next, from + i ] ]
                            : [ [ to + a, to + b, from + next ], [ to + a, from + next, from + i ] ]
                        )
            ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// a quarter of an ellipse (a circle when r_x and r_y match), as corner_steps + 1 points from
// from_angle on, anticlockwise

function _CornerArc( center, r_x, r_y, from_angle ) = [
    for( i = [ 0 : corner_steps ] )
        let( angle = from_angle + 90 * i / corner_steps )
            center + [ r_x * cos( angle ), r_y * sin( angle ) ]
    ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// a rectangle x and y out from the middle each way: the top left corner's arc, the top right
// corner's arc, then the sharp bottom right and bottom left corners. the top is -y, away from the
// table

function _TopRoundedOutline( x, y, top_r ) = concat(
    _CornerArc( [ -x + top_r, -y + top_r ], top_r, top_r, 180 ),
    _CornerArc( [ x - top_r, -y + top_r ], top_r, top_r, 270 ),
    [ [ x, y ], [ -x, y ] ]
    );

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
