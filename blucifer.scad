include <modules/utils.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-base";
// render_mode = "print-text";
// render_mode = "print-3mf";
// render_mode = "preview-test";
// render_mode = "print-test-base";
// render_mode = "print-test-text";
// render_mode = "print-3mf-test";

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

// from the inside of the wall in to the face the led strip sticks to; the leds themselves sit a
// couple of mm closer, by the strip's thickness
led_strip_gap = 6.0;

led_backer_wall = 1.6;

// the test piece is a wedge of the base holding these letters of text_bottom_line (0 is the first),
// cut through the gaps either side of them, with the top line and an led backer behind
test_first_letter_index = 2;
test_last_letter_index = 5;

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

led_backer_r = base_r - base_wall - led_strip_gap;

// the text is cut from halfway across the empty gap in front of the leds, so it can't cut the
// backer and doesn't end on any other face
text_cut_inner_r = base_r - base_wall - led_strip_gap / 2;

// _WrappedText puts the middle of the line at -y (-90 degrees) and each letter at its arc distance
// from there, so the gaps before the first test letter and after the last one are at these angles
text_bottom_advance_list = _TextAdvanceList( text_bottom_line, text_bottom_font_size );
test_start_angle = -90
    + ( SumTo( text_bottom_advance_list, test_first_letter_index )
        - SumList( text_bottom_advance_list ) / 2 )
    / base_r * 180 / PI;
test_end_angle = -90
    + ( SumTo( text_bottom_advance_list, test_last_letter_index + 1 )
        - SumList( text_bottom_advance_list ) / 2 )
    / base_r * 180 / PI;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    color( base_color )
        Base();
    color( text_color )
        BaseText();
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
else if( render_mode == "preview-test" )
{
    color( base_color )
        TestBase();
    color( text_color )
        TestBaseText();
}
else if( render_mode == "print-test-base" )
{
    _FlipForPrinting()
        TestBase();
}
else if( render_mode == "print-test-text" )
{
    _FlipForPrinting()
        TestBaseText();
}
else if( render_mode == "print-3mf-test" )
{
    _FlipForPrinting()
        color( base_color )
            TestBase();
    _FlipForPrinting()
        color( text_color )
            TestBaseText();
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

// a wedge of the base to try led strips behind the text; end walls close the sides so the only
// light out is through the letters, and the strip sticks to the backer at any height, wires out the
// bottom
module TestBase()
{
    difference()
    {
        intersection()
        {
            _TestSector();

            union()
            {
                _BaseBody();

                // trimmed to the outside shape, the end walls run into the bevel
                intersection()
                {
                    rotate_extrude()
                        _BaseProfile();

                    union()
                    {
                        _TestLedBacker();

                        _TestEndWalls();
                    }
                }
            }
        }

        _TextCut();
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module TestBaseText()
{
    intersection()
    {
        _TestSector();

        BaseText();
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

// hangs from the top, overlapping into it by half the wall
module _TestLedBacker()
{
    difference()
    {
        cylinder( r = led_backer_r, h = base_z - base_wall / 2 );

        translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
            cylinder( r = led_backer_r - led_backer_wall, h = base_z );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// one at each side of the wedge, inside it, from the backer out into the side wall and up into the
// top; each pokes DIFFERENCE_CLEARANCE out past its edge so _TestSector trims it there
module _TestEndWalls()
{
    inner_r = led_backer_r - led_backer_wall;

    rotate([ 0, 0, test_start_angle ])
        translate([ inner_r, -DIFFERENCE_CLEARANCE, 0 ])
            cube([
                base_r - base_wall / 2 - inner_r,
                base_wall + DIFFERENCE_CLEARANCE,
                base_z - base_wall / 2
                ]);

    rotate([ 0, 0, test_end_angle ])
        translate([ inner_r, -base_wall, 0 ])
            cube([
                base_r - base_wall / 2 - inner_r,
                base_wall + DIFFERENCE_CLEARANCE,
                base_z - base_wall / 2
                ]);
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a pie slice from test_start_angle to test_end_angle, taller than the base
module _TestSector()
{
    sector_r = base_r * 2;
    angle_list = [ test_start_angle, ( test_start_angle + test_end_angle ) / 2, test_end_angle ];

    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
        linear_extrude( base_z + DIFFERENCE_CLEARANCE * 2 )
            polygon([
                [ 0, 0 ],
                for( angle = angle_list )
                    [ sector_r * cos( angle ), sector_r * sin( angle ) ]
                ]);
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
