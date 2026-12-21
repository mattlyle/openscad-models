include <modules/utils.scad>
include <modules/rounded-cube.scad>
include <modules/text-label.scad>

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
enclosure_corner_r = 3.0;

// how far the shroud's mouth reaches past the enclosure on each side, and how far it sticks out
shroud_flare_x = 35.0;
shroud_z = 60.0;

shroud_mouth_corner_r = 40.0;
shroud_wall_width = 2.4;

// preview layout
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
    // then stood upright with the front facing -y
    fan_preview_z = enclosure_plate_z + preview_explode_z;
    front_preview_z =
        fan_preview_z + fan_with_feet_z + preview_explode_z + enclosure_plate_z + shroud_z;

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
        translate([ shroud_x * 1.5 + enclosure_x / 2 + preview_spacing_x * 2, 0, 0 ])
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
        hull()
        {
            // a thin slab, just for the hull to reach down to
            linear_extrude( height = DIFFERENCE_CLEARANCE )
                _RoundedSquare( x = shroud_x, r = shroud_mouth_corner_r );

            translate([ 0, 0, shroud_z ])
                _FanEnclosureHalfOutside();
        }

        translate([ 0, 0, shroud_z ])
            _FanEnclosureHalfCutouts();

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
                    _RoundedSquare(
                        x = shroud_x - shroud_wall_width * 2,
                        r = shroud_mouth_corner_r - shroud_wall_width
                        );

            translate([ 0, 0, shroud_z ])
                cylinder( r = fan_opening_r, h = DIFFERENCE_CLEARANCE );
        }
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// the exhaust side; the filter slot will be added here

module FanEnclosureBack()
{
    difference()
    {
        _FanEnclosureHalfOutside();
        _FanEnclosureHalfCutouts();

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
// separate so the front can hull the shroud onto the outside before anything is cut

module _FanEnclosureHalfOutside()
{
    translate([ -enclosure_x / 2, -enclosure_x / 2, 0 ])
        RoundedCube(
            x = enclosure_x,
            y = enclosure_x,
            z = enclosure_half_z,
            r = enclosure_corner_r,
            round_top = false,
            round_bottom = false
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
// a square with rounded corners, centered on the origin

module _RoundedSquare( x, r )
{
    offset( r = r )
        square( x - r * 2, center = true );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
