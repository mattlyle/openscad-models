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

// the wire channel runs up the middle of the left hind leg, through the body and up the neck to
// the point between the eyes; each point is near the thickest part of the cross section there
horse_wire_path_list = [
    [ 1.9, 3.0, 24.9 ],
    [ 1.65, 5.3, 30.15 ],
    [ 2.0, 7.6, 33.0 ],
    [ 2.15, 8.0, 36.0 ],
    [ 3.1, 5.5, 40.0 ],
    [ 2.7, 4.1, 43.0 ],
    [ 0.5, 5.0, 47.0 ],
    [ -1.2, 4.5, 53.0 ],
    [ -1.2, -3.6, 58.0 ],
    [ -1.2, -5.4, 63.0 ],
    [ -1.2, -6.5, 68.0 ],
    [ -1.2, -6.0, 73.0 ],
    [ -1.2, -4.5, 78.0 ],
    [ -1.2, -5.0, 82.0 ],
    [ -1.2, -7.0, 85.0 ],
    [ -1.2, -9.0, 88.0 ],
    [ -1.2, -10.3, 90.5 ]
    ];

// the middle of each eye is horse_eye_offset_x either side of horse_mid_x, roughly at the surface
horse_eye_y = -10.3;
horse_eye_z = 90.5;
horse_eye_offset_x = 3.4;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-base";
// render_mode = "print-text";
// render_mode = "print-3mf";
// render_mode = "print-horse";
// render_mode = "preview-wires";

// the build script passes in the real version when it renders, so leave this as a placeholder
BUILD_SCRIPT_VERSION = "vXX";

base_r = 120.0 / 2;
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

text_top_line = "Cult of";
text_top_font_size = 6.75;

// sized to fill the wall under the top line, as large as fits both of these limits
text_bottom_line = "BLUCIFER";
text_bottom_max_angle = 150;

// both lines are repeated around the base at each of these angles, 0 is the front (-y)
text_side_angle_list = [ 0, 180 ];

// kept clear above the text (below the bevel) and below it (above the bottom edge)
text_margin_z = 2.5;

// between the bottom of the top line and the top of the bottom line
text_line_gap = 3.0;

// how far the letter holes reach in past the inside of the wall, so they don't end on its face
text_cut_overrun = 3.0;

// gives a horse about 205 mm tall; it has to match horse_stl_scale
horse_scale = 2.85;

horse_color = "royalblue";

// the 0402 leds come with fine enamelled leads, so this only has to pass the wires; the hind leg
// is the tightest spot, with about 1.9 mm of wall left around it
wire_channel_d = 1.5;


// through the top of the base under the hind leg, wider than the channel so the two line up easily
base_wire_hole_d = 3.0;

// at each eye, a pocket for the led that lets it sit just under the surface
eye_led_pocket_d = 2.0;
eye_led_pocket_x = 1.5;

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

// in Horse(): the hooves are cut flat at z 0, horse_mid_x is at x 0, the old base center at y 0
assert(
    horse_scale == horse_stl_scale,
    str(
        "horse_scale is ", horse_scale, " but ", horse_stl, " was grown by ", horse_stl_grow,
        " mm for ", horse_stl_scale
        )
    );

horse_wire_path_scaled_list = [ for( point = horse_wire_path_list ) _HorsePoint( point ) ];
horse_eye_scaled = _HorsePoint([ horse_mid_x, horse_eye_y, horse_eye_z ]);
horse_eye_offset_scaled_x = horse_eye_offset_x * horse_scale;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    color( base_color )
        Base();
    color( text_color )
        BaseText();
    translate([ 0, 0, base_z ])
        color( horse_color )
            Horse();
}
else if( render_mode == "preview-wires" )
{
    // the horse see-through so the channel shows
    translate([ 0, 0, base_z ])
    {
        color( "red" )
            _HorseWires();
        color( horse_color, 0.3 )
            Horse();
    }
}
else if( render_mode == "print-base" )
{
    _FlipForPrinting()
        Base();
}
else if( render_mode == "print-text" )
{
    _FlipForPrinting()
        BaseText();
}
else if( render_mode == "print-3mf" )
{
    // flipped one at a time, lazy-union only keeps top level objects separate
    _FlipForPrinting()
        color( base_color )
            Base();
    _FlipForPrinting()
        color( text_color )
            BaseText();
}
else if( render_mode == "print-horse" )
{
    Horse();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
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

// stands on its hooves at z 0, printed separately and glued onto the base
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

// spheres hulled pairwise along the path, starting below the hooves so the channel opens out the
// bottom, then a bore across the head through both eyes with an led pocket at each end
module _HorseWires()
{
    first_point = horse_wire_path_scaled_list[ 0 ];
    point_list = concat(
        [[ first_point.x, first_point.y, -wire_channel_d ]],
        horse_wire_path_scaled_list
        );

    for( i = [ 0 : len( point_list ) - 2 ] )
        hull()
        {
            translate( point_list[ i ] )
                sphere( d = wire_channel_d );
            translate( point_list[ i + 1 ] )
                sphere( d = wire_channel_d );
        }

    translate( horse_eye_scaled )
        rotate([ 0, 90, 0 ])
        {
            cylinder(
                d = wire_channel_d,
                h = ( horse_eye_offset_scaled_x + eye_led_pocket_x ) * 2,
                center = true
                );

            for( side = [ -1, 1 ] )
                translate([ 0, 0, side * horse_eye_offset_scaled_x ])
                    cylinder( d = eye_led_pocket_d, h = eye_led_pocket_x * 2, center = true );
        }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// upside down, so the top prints flat on the bed instead of bridging the whole cavity
module _FlipForPrinting()
{
    translate([ 0, 0, base_z ])
        rotate([ 180, 0, 0 ])
            children();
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
