include <modules/utils.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

// made from assets/Blucifer.stl by scripts/prepare-blucifer-horse.py: just the horse, in mm,
// repaired, with the hooves cut flat at the old base top; the horse_* measurements below are in its
// coordinates
horse_stl = "assets/Blucifer_horse_fixed.stl";

// the script also grew its surface by this much at this horse_scale, to thicken the legs; re-run it
// with --scale and --grow to change either, then update these
horse_stl_scale = 2.85;
horse_stl_grow = 1.0;

// the horse is mirror symmetric about this
horse_mid_x = -1.2;

// the middle of the old base, and its top, where the hooves are cut flat
horse_old_base_center_y = 0.3;
horse_old_base_top_z = 24.9;

// the wire channel is a smooth curve through these points, up the middle of the left hind leg,
// through the body and up into the neck, where the channels from the two eyes join it; they were
// fitted to the grown horse so every bend is gentle (36 mm radius or more), leaving about 1.25 mm
// of wall around a 2 mm channel, so re-check them if the scale or growth changes
horse_wire_path_list = [
    [ 1.73, 3.59, 24.9 ],
    [ 1.59, 6.17, 29.75 ],
    [ 1.87, 7.36, 34.69 ],
    [ 2.14, 6.8, 40.22 ],
    [ 2.3, 3.79, 48.14 ],
    [ -0.51, 0.0, 58.15 ],
    [ -1.2, -4.05, 67.92 ],
    [ -1.2, -5.48, 79.89 ]
    ];

// the middle of each eye, horse_eye_offset_x either side of horse_mid_x on the grown surface; set
// from photos of real horses and of the statue: seen from the front, about 30% of the way down
// from the ears to the muzzle, on the outside edge of the face, about 7 mm back from its front
horse_eye_y = -11.91;
horse_eye_z = 88.79;
horse_eye_offset_x = 2.73;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-horse-main";
// render_mode = "print-horse-text";
// render_mode = "print-base";

// preview only: the gap left between the base and the core dropped out of it, and how far apart
// the side by side views are
preview_core_drop = 10.0;
preview_spacing = 160.0;

// the build script passes in the real version when it renders, so leave this as a placeholder
BUILD_SCRIPT_VERSION = "vXX";

// wide enough for the strip ring round the battery holder to leave the strip's light room to
// spread before it reaches the letters
base_r = 122.0 / 2;
base_z = 50.0;

// 45 degree chamfer on the top outside edge
base_top_bevel = 5.0;

base_color = "dimgray";

// a light, translucent filament so the leds behind it glow through
text_color = "white";

// full thickness of the side wall and the top, like the thick (dark) part of a lithophane
base_wall = 3.0;

// the letters go all the way through the base; the text part only fills this much of each hole,
// flush with the outside, so it's thin enough for the leds to shine through
text_skin = 0.6;

text_font = "Liberation Sans:style=Bold";

text_top_line = "Order of";
text_top_font_size = 6.75;

// sized to fill the wall under the top line, as large as fits both of these limits
text_bottom_line = "BLUCIFER";
text_bottom_max_angle = 150;

// both lines are repeated around the base at each of these angles, 0 is the front (-y), where the
// horse faces; 90 and 270 put them on its two sides
text_side_angle_list = [ 70, 250 ];

// kept clear above the text (below the bevel) and below it (above the bottom edge)
text_margin_z = 2.5;

// between the bottom of the top line and the top of the bottom line
text_line_gap = 3.0;

// how far the letter holes reach in past the inside of the wall, so they don't end on its face
text_cut_overrun = 3.0;

// gives a horse about 205 mm tall; it has to match horse_stl_scale
horse_scale = 2.85;

horse_color = "royalblue";

// carries all four leds' leads, so wide enough that the second pair slides past the first
wire_channel_d = 2.0;

// each eye's channel starts out this narrow, for this far from the bottom of its pocket, so the
// head isn't hollowed out right behind the eye; it can be opened up by hand if it's too tight
eye_channel_d = 1.5;
eye_channel_narrow_length = 4.0;

// how many steps each piece of the curve between two path points is drawn with, and the facets on
// the spheres the steps are hulled from
wire_channel_steps = 8;
wire_channel_fn = 16;

// through the top of the base under the hind leg, wider than the channel so the two line up easily
base_wire_hole_d = 3.0;

// at each eye, a pocket for the led that lets it sit just under the surface, wide enough for a
// lens to fill, so the eye shows bigger than the led itself
eye_led_pocket_d = 3.0;
eye_led_pocket_h = 1.5;

// each led pocket looks out of the side of the head turned this far forward and up, so the eyes
// show from the front as a horse's do (the surface there faces about 35 forward and 8 down); its
// channel heads straight in from the bottom of the pocket, then curves round to join the main
// channel at its top, heading down it; the lengths set how far the curve keeps each of those
// directions, so together they set how gentle it is (about 13.6 mm radius, with the narrow head
// the limit)
eye_look_forward_angle = 45;
eye_look_up_angle = 5;
eye_channel_eye_length = 8;
eye_channel_neck_length = 20;

// the core is the inner part: it slides up into the open bottom of the base and becomes its bottom
// face; the battery holder, the led strip and the wiring will go on it
core_color = "orange";
core_clearance = 0.3;
core_floor_h = 3.0;

// preview only for now: the 4xAA holder lying flat on the core's floor, with room at the back (+y)
// end for its leads to bend up
battery_holder_x = 64.3;
battery_holder_y = 68.2;
battery_holder_z = 20.0;
battery_lead_room_y = 4.0;
battery_color = "black";
battery_lead_room_color = "red";

// the led strip sticks round the outside of this ring, facing out through the letters; it clears
// the holder's corners, and runs up from the floor to the top of the text
strip_ring_wall = 1.6;
strip_ring_clearance = 0.5;

// the strip, measured; two rows of it go round the ring, one behind each line of text
strip_w = 8.1;
strip_t = 2.0;
strip_color = "white";

// at least this much between the face of the strip and the inside of the base's wall
strip_light_gap_min = 5.0;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 64 : 256;

text_top_metrics = textmetrics( text = text_top_line, size = text_top_font_size, font = text_font );

// textmetrics scales with the font size, so size 1 metrics give the size that fits each limit
text_bottom_size_1_metrics = textmetrics( text = text_bottom_line, size = 1, font = text_font );

// the top line sits right under the bevel
text_top_top_z = base_z - base_top_bevel - text_margin_z;
text_top_baseline_z = text_top_top_z - text_top_metrics.size.y - text_top_metrics.position.y;

// the space left for the bottom line, between the top line and the bottom edge
text_bottom_space_z = text_top_top_z
    - text_top_metrics.size.y
    - text_line_gap
    - text_margin_z;

text_bottom_font_size = min(
    text_bottom_space_z / text_bottom_size_1_metrics.size.y,
    base_r * text_bottom_max_angle * PI / 180 / SumList( _TextAdvanceList( text_bottom_line, 1 ) )
    );
text_bottom_z = text_bottom_size_1_metrics.size.y * text_bottom_font_size;

// centered in its space, in case the width limit is the one that set the size
text_bottom_baseline_z = text_margin_z
    + ( text_bottom_space_z - text_bottom_z ) / 2
    - text_bottom_size_1_metrics.position.y * text_bottom_font_size;

text_cut_inner_r = base_r - base_wall - text_cut_overrun;

base_inner_r = base_r - base_wall;
core_r = base_inner_r - core_clearance;

// the holder's corners, its leads' room included, are the farthest out
strip_ring_inner_r = norm([ battery_holder_x, battery_holder_y + battery_lead_room_y ]) / 2
    + strip_ring_clearance;
strip_ring_outer_r = strip_ring_inner_r + strip_ring_wall;
strip_ring_top_z = text_top_top_z;
strip_light_gap = base_inner_r - ( strip_ring_outer_r + strip_t );

// the bottom row is centered on the bottom line; the top line is shorter than the strip is wide, so
// the top row sits flush with the top of the ring rather than sticking out above it
strip_row_bottom_z_list = [
    text_margin_z + text_bottom_space_z / 2 - strip_w / 2,
    strip_ring_top_z - strip_w
    ];

assert(
    strip_row_bottom_z_list[ 1 ] >= strip_row_bottom_z_list[ 0 ] + strip_w,
    "the two strip rows overlap"
    );
assert( strip_row_bottom_z_list[ 0 ] >= core_floor_h, "the bottom strip row runs into the floor" );

assert(
    strip_light_gap >= strip_light_gap_min,
    str( "only ", strip_light_gap, " mm between the strip and the base's wall; make base_r bigger" )
    );

// in Horse(): the hooves are cut flat at z 0, horse_mid_x is at x 0, the old base center at y 0
assert(
    horse_scale == horse_stl_scale,
    str(
        "horse_scale is ", horse_scale, " but ", horse_stl, " was grown by ", horse_stl_grow,
        " mm for ", horse_stl_scale
        )
    );

horse_wire_path_scaled_list = [ for( point = horse_wire_path_list ) _HorsePoint( point ) ];
horse_wire_curve_list = _CatmullRom( horse_wire_path_scaled_list, wire_channel_steps );

// the eye channels join where the main channel ends, carrying on in the direction it ends in
horse_wire_end = horse_wire_path_scaled_list[ len( horse_wire_path_scaled_list ) - 1 ];
horse_wire_end_down_vector = _Unit(
    horse_wire_path_scaled_list[ len( horse_wire_path_scaled_list ) - 2 ] - horse_wire_end
    );

horse_eye_scaled = _HorsePoint([ horse_mid_x, horse_eye_y, horse_eye_z ]);

// both eyes, -1 is the one on the -x side
eye_side_list = [ -1, 1 ];

// for each eye, the direction from the eye in to its channel, the bottom of its pocket, the curve
// from there to horse_wire_end, and the channel's diameter at each point of the curve
eye_in_vector_list = [
    for( side = eye_side_list )
        [
            -side * cos( eye_look_up_angle ) * cos( eye_look_forward_angle ),
            cos( eye_look_up_angle ) * sin( eye_look_forward_angle ),
            -sin( eye_look_up_angle )
            ]
    ];
eye_pocket_bottom_list = [
    for( i = [ 0 : 1 ] )
        horse_eye_scaled
            + [ eye_side_list[ i ] * horse_eye_offset_x * horse_scale, 0, 0 ]
            + eye_in_vector_list[ i ] * eye_led_pocket_h
    ];
eye_wire_curve_list = [
    for( i = [ 0 : 1 ] )
        _Bezier(
            [
                eye_pocket_bottom_list[ i ],
                eye_pocket_bottom_list[ i ] + eye_in_vector_list[ i ] * eye_channel_eye_length,
                horse_wire_end - horse_wire_end_down_vector * eye_channel_neck_length,
                horse_wire_end
                ],
            wire_channel_steps * 2
            )
    ];
eye_wire_d_list = [
    for( i = [ 0 : 1 ] )
        let(
            curve = eye_wire_curve_list[ i ],
            step_length_list = [
                for( j = [ 1 : len( curve ) - 1 ] )
                    norm( curve[ j ] - curve[ j - 1 ] )
                ]
            )
        [
            for( j = [ 0 : len( curve ) - 1 ] )
                SumTo( step_length_list, j ) < eye_channel_narrow_length
                    ? eye_channel_d
                    : wire_channel_d
            ]
    ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    // left to right: everything, with the core dropped out of the bottom; the outer part alone;
    // the core alone
    _OuterPart();
    translate([ 0, 0, -core_floor_h - preview_core_drop ])
        _CoreWithParts();

    translate([ preview_spacing, 0, 0 ])
        _OuterPart();

    translate([ preview_spacing * 2, 0, 0 ])
        _CoreWithParts();
}
else if( render_mode == "print-horse-main" )
{
    // the outer part: the horse and the outside of the base as one piece, upright, with holes for
    // the letters; print it together with print-horse-text, which lines up with it
    Base();
    translate([ 0, 0, base_z ])
        Horse();
}
else if( render_mode == "print-horse-text" )
{
    BaseText();
}
else if( render_mode == "print-base" )
{
    // the inner part
    Core();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the horse on the base with its text, all printed separately, as they go together
module _OuterPart()
{
    color( base_color )
        Base();
    color( text_color )
        BaseText();
    translate([ 0, 0, base_z ])
        color( horse_color )
            Horse();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the core with the parts that will sit on it, for the preview
module _CoreWithParts()
{
    color( core_color )
        Core();

    // the holder and its leads' room together are centered on the floor
    translate([
        -battery_holder_x / 2,
        -( battery_holder_y + battery_lead_room_y ) / 2,
        core_floor_h
        ])
    {
        color( battery_color )
            cube([ battery_holder_x, battery_holder_y, battery_holder_z ]);

        translate([ 0, battery_holder_y, 0 ])
            color( battery_lead_room_color, 0.4 )
                cube([ battery_holder_x, battery_lead_room_y, battery_holder_z ]);
    }

    // the strip's back is sunk a hair into the ring, so the two faces don't sit on top of each other
    // and flicker in the preview
    for( row_bottom_z = strip_row_bottom_z_list )
        translate([ 0, 0, row_bottom_z ])
            color( strip_color )
                difference()
                {
                    cylinder( r = strip_ring_outer_r + strip_t, h = strip_w );

                    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                        cylinder(
                            r = strip_ring_outer_r - DIFFERENCE_CLEARANCE,
                            h = strip_w + DIFFERENCE_CLEARANCE * 2
                            );
                }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module Base()
{
    difference()
    {
        _BaseBody();

        _TextCut();

        // the wires come out of the bottom of the hind leg straight down into the base
        translate([
            horse_wire_path_scaled_list[ 0 ].x,
            horse_wire_path_scaled_list[ 0 ].y,
            base_z - base_wall - DIFFERENCE_CLEARANCE
            ])
            cylinder( d = base_wire_hole_d, h = base_wall + DIFFERENCE_CLEARANCE * 2 );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// shown in place; it prints as it sits, floor down
module Core()
{
    ring_h = strip_ring_top_z - core_floor_h + DIFFERENCE_CLEARANCE;

    cylinder( r = core_r, h = core_floor_h );

    translate([ 0, 0, core_floor_h - DIFFERENCE_CLEARANCE ])
        difference()
        {
            cylinder( r = strip_ring_outer_r, h = ring_h );

            translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                cylinder( r = strip_ring_inner_r, h = ring_h + DIFFERENCE_CLEARANCE * 2 );
        }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// stands on its hooves at z 0; printed as one piece with the outside of the base
module Horse()
{
    difference()
    {
        _HorseShape();

        _HorseWires();
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// fills the outer text_skin of each letter hole in Base(); its outside is cut by the same
// rotate_extrude as the base so the two surfaces line up exactly
module BaseText()
{
    intersection()
    {
        _BothTextLines();

        difference()
        {
            rotate_extrude()
                _BaseProfile();

            translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                rotate_extrude()
                    square([ base_r - text_skin, base_z + DIFFERENCE_CLEARANCE * 2 ]);
        }
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module _BaseBody()
{
    difference()
    {
        rotate_extrude()
            _BaseProfile();

        // the cavity is the outside shape shrunk by the wall, stretched down first so the bottom
        // comes out open
        rotate_extrude()
            intersection()
            {
                offset( delta = -base_wall )
                    union()
                    {
                        _BaseProfile( mirrored = true );

                        translate([ -base_r, -base_wall - DIFFERENCE_CLEARANCE ])
                            square([ base_r * 2, base_wall + DIFFERENCE_CLEARANCE ]);
                    }

                translate([ 0, -base_wall, 0 ])
                    square([ base_r, base_z + base_wall ]);
            }
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the letters run out past the outside, so they cut clean through the wall
module _TextCut()
{
    difference()
    {
        _BothTextLines();

        translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
            cylinder( r = text_cut_inner_r, h = base_z + DIFFERENCE_CLEARANCE * 2 );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the stl scaled and moved into the Horse() frame
module _HorseShape()
{
    scale( horse_scale )
        translate([ -horse_mid_x, -horse_old_base_center_y, -horse_old_base_top_z ])
            import( horse_stl );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the main channel, opening out under the hoof, and each eye's channel with the led pocket at its
// end
module _HorseWires()
{
    first_point = horse_wire_curve_list[ 0 ];

    main_point_list = concat(
        [[ first_point.x, first_point.y, -wire_channel_d ]],
        horse_wire_curve_list
        );
    _WireChannel( main_point_list, [ for( point = main_point_list ) wire_channel_d ] );

    for( i = [ 0 : 1 ] )
    {
        _WireChannel( eye_wire_curve_list[ i ], eye_wire_d_list[ i ] );

        // pointing back out of the eye, long enough to come out through the surface
        out_vector = -eye_in_vector_list[ i ];
        translate( eye_pocket_bottom_list[ i ] )
            rotate([ 0, acos( out_vector.z ), atan2( out_vector.y, out_vector.x ) ])
                cylinder( d = eye_led_pocket_d, h = eye_led_pocket_h * 2, $fn = wire_channel_fn );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// spheres hulled pairwise along a list of points, each sphere its own diameter from d_list
module _WireChannel( point_list, d_list )
{
    for( i = [ 0 : len( point_list ) - 2 ] )
        hull()
        {
            translate( point_list[ i ] )
                sphere( d = d_list[ i ], $fn = wire_channel_fn );
            translate( point_list[ i + 1 ] )
                sphere( d = d_list[ i + 1 ], $fn = wire_channel_fn );
        }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module _BothTextLines()
{
    for( side_angle = text_side_angle_list )
    {
        rotate([ 0, 0, side_angle ])
        {
            translate([ 0, 0, text_top_baseline_z ])
                _WrappedText( text_top_line, text_top_font_size );

            translate([ 0, 0, text_bottom_baseline_z ])
                _WrappedText( text_bottom_line, text_bottom_font_size );
        }
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// half the cross section, x is the radius; mirrored = true draws both halves so an offset() doesn't
// pull the center edge away from the axis
module _BaseProfile( mirrored = false )
{
    points_list = [
        [ 0, 0 ],
        [ base_r, 0 ],
        [ base_r, base_z - base_top_bevel ],
        [ base_r - base_top_bevel, base_z ],
        [ 0, base_z ]
        ];

    polygon( points_list );

    if( mirrored )
    {
        mirror([ 1, 0, 0 ])
            polygon( points_list );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// each character stands flat at its own angle around the base, centered on -y and reading left to
// right from outside; it's extruded from the center out past the wall
module _WrappedText( text_string, font_size )
{
    advance_list = _TextAdvanceList( text_string, font_size );
    total_x = SumList( advance_list );

    for( i = [ 0 : len( text_string ) - 1 ] )
    {
        // distance along the outside of the wall from the middle of the line to this character
        arc_x = SumTo( advance_list, i ) + advance_list[ i ] / 2 - total_x / 2;

        rotate([ 0, 0, arc_x / base_r * 180 / PI ])
            rotate([ 90, 0, 0 ])
                linear_extrude( base_r + base_wall )
                    text(
                        text_string[ i ],
                        size = font_size,
                        font = text_font,
                        halign = "center",
                        valign = "baseline"
                        );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// how far along the line each character moves the next one, per character
function _TextAdvanceList( text_string, font_size ) =
    [
        for( c = text_string )
            textmetrics( text = c, size = font_size, font = text_font ).advance.x
        ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a point in the stl's coordinates moved into the Horse() frame
function _HorsePoint( point ) = [
    ( point.x - horse_mid_x ) * horse_scale,
    ( point.y - horse_old_base_center_y ) * horse_scale,
    ( point.z - horse_old_base_top_z ) * horse_scale
    ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

function _Unit( vector ) = vector / norm( vector );

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a smooth curve through every point in the list, steps points per piece between two of them; the
// first and last points are repeated so the curve reaches both ends
function _CatmullRom( point_list, steps ) =
    let(
        last = len( point_list ) - 1,
        padded_list = concat( [ point_list[ 0 ] ], point_list, [ point_list[ last ] ] )
        )
    concat(
        [
            for( i = [ 1 : last ], step = [ 0 : steps - 1 ] )
                let(
                    t = step / steps,
                    p0 = padded_list[ i - 1 ],
                    p1 = padded_list[ i ],
                    p2 = padded_list[ i + 1 ],
                    p3 = padded_list[ i + 2 ]
                    )
                0.5 * (
                    2 * p1
                    + ( p2 - p0 ) * t
                    + ( 2 * p0 - 5 * p1 + 4 * p2 - p3 ) * t * t
                    + ( 3 * p1 - p0 - 3 * p2 + p3 ) * t * t * t
                    )
            ],
        [ point_list[ last ] ]
        );

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a cubic bezier curve from the first of the four points to the last, steps + 1 points along it
function _Bezier( control_list, steps ) =
    [
        for( step = [ 0 : steps ] )
            let( t = step / steps )
            control_list[ 0 ] * pow( 1 - t, 3 )
                + control_list[ 1 ] * 3 * pow( 1 - t, 2 ) * t
                + control_list[ 2 ] * 3 * ( 1 - t ) * t * t
                + control_list[ 3 ] * pow( t, 3 )
        ];
