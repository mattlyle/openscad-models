include <modules/utils.scad>
include <modules/bin-helper.scad>
include <modules/text-label.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

scraper_x = 39.6;
scraper_y = 8.0;

// the spare blades, stood on edge
scraper_blades_x = 15.0;
scraper_blades_y = 18.1;
scraper_blades_z = 25.0;

snips_x = 51.8;
snips_y = 12.2;

ipa_bottle_r = 32.5 / 2;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-bin";
// render_mode = "print-text";
// render_mode = "print-3mf";

// the build script passes in the real version when it renders, so leave this as a placeholder
BUILD_SCRIPT_VERSION = "vXX";

bin_color = "white";
label_color = "black";

// the inside of the open bin for the filament roll keepers; it sets the width of the whole bin
roll_keepers_x = 68.0;
roll_keepers_y = 68.0;

bin_z = 45;

// the scraper, snips and bottle stop here even if the bin gets taller, so they don't sink into it
tool_cutout_z = 43;

wall_width = 2.0;
corner_rounding_r = 1.0;

// gap around each tool
clearance = 1.0;

// the labels sit on top of the bin, in front of the cutout they name
label_font = "DejaVu Sans:style=Bold";
label_font_size = 4.8;
label_depth = 0.4;

// between each label and the cutout it names
label_spacing_y = 1.0;

// between each label and the section in front of it
section_spacing_y = 6.0;

scraper_label_list = [ "Scraper" ];
scraper_blades_label_list = [ "Blades" ];
snips_label_list = [ "90° Snips" ];
ipa_label_list = [ "Isopropyl Alcohol" ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

bin_x = roll_keepers_x + wall_width * 2;

// never cut through the floor if the bin gets shorter
tool_z = min( tool_cutout_z, bin_z - wall_width );

roll_keepers_cutout = BinHelperCube( roll_keepers_x, roll_keepers_y );
scraper_cutout = BinHelperCube( scraper_x + clearance * 2, scraper_y + clearance * 2, tool_z );
scraper_blades_cutout = BinHelperCube(
    scraper_blades_x + clearance * 2,
    scraper_blades_y + clearance * 2,
    scraper_blades_z
    );
snips_cutout = BinHelperCube( snips_x + clearance * 2, snips_y + clearance * 2, tool_z );
ipa_cutout = BinHelperCylinder( ipa_bottle_r + clearance, tool_z );

scraper_footprint = BinHelperCutoutFootprint( scraper_cutout );
scraper_blades_footprint = BinHelperCutoutFootprint( scraper_blades_cutout );
snips_footprint = BinHelperCutoutFootprint( snips_cutout );
ipa_footprint = BinHelperCutoutFootprint( ipa_cutout );

label_font_metrics = fontmetrics( size = label_font_size, font = label_font );

// front to back: the roll keepers, the blades with the scraper beside them, the snips, the bottle
scraper_row_y = wall_width + roll_keepers_y
    + LabelAreaY( max( len( scraper_label_list ), len( scraper_blades_label_list ) ) );
snips_row_y = scraper_row_y
    + max( scraper_footprint.y, scraper_blades_footprint.y )
    + LabelAreaY( len( snips_label_list ) );
ipa_row_y = snips_row_y + snips_footprint.y + LabelAreaY( len( ipa_label_list ) );

bin_size_vector = [ bin_x, ipa_row_y + ipa_footprint.y + wall_width, bin_z ];

echo( str( "Bin Size: ", bin_size_vector ) );

scraper_location = [ bin_x - wall_width - scraper_footprint.x, scraper_row_y ];

// centered in the space left between the side of the bin and the scraper
scraper_blades_location = [
    CalculateOffsetToCenter( scraper_location.x, scraper_blades_footprint.x ),
    scraper_row_y
    ];

snips_location = [ CalculateOffsetToCenter( bin_x, snips_footprint.x ), snips_row_y ];

// cylinders are located by their center
ipa_location = [ bin_x / 2, ipa_row_y + ipa_footprint.y / 2 ];

cutout_list = [
    roll_keepers_cutout,
    scraper_cutout,
    scraper_blades_cutout,
    snips_cutout,
    ipa_cutout
    ];

cutout_location_list = [
    [ wall_width, wall_width ],
    scraper_location,
    scraper_blades_location,
    snips_location,
    ipa_location
    ];

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    color( bin_color )
        PrinterToolsBin();

    color( label_color )
        PrinterToolsBinText();
}
else if( render_mode == "print-bin" )
{
    PrinterToolsBin();
}
else if( render_mode == "print-text" )
{
    PrinterToolsBinText();
}
else if( render_mode == "print-3mf" )
{
    color( bin_color )
        PrinterToolsBin();

    color( label_color )
        PrinterToolsBinText();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// how much space a label with the given number of lines needs in front of its cutout

function LabelAreaY( line_count ) =
    label_font_metrics.nominal.ascent
        - label_font_metrics.nominal.descent
        + label_font_metrics.interline * ( line_count - 1 )
        + label_spacing_y
        + section_spacing_y;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module PrinterToolsBin()
{
    difference()
    {
        BinHelperBin(
            bin_size_vector,
            cutout_list,
            cutout_location_list,
            corner_rounding_r = corner_rounding_r,
            floor_z = wall_width
            );

        // remove the inset text
        PrinterToolsBinText( is_cutout = true );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// every label, all printed in the one label color

module PrinterToolsBinText( is_cutout = false )
{
    _ToolLabel( scraper_label_list, scraper_cutout, scraper_location, is_cutout );

    _ToolLabel(
        scraper_blades_label_list,
        scraper_blades_cutout,
        scraper_blades_location,
        is_cutout
        );

    _ToolLabel( snips_label_list, snips_cutout, snips_location, is_cutout );

    _ToolLabel( ipa_label_list, ipa_cutout, ipa_location, is_cutout );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a label in the recess on top of the bin, centered in front of its cutout; the first line sits
// closest to the cutout and the rest step down toward the front of the bin
//
// placed by the font's line height rather than each word's own outline, so labels in the same row
// share a baseline whether or not they have a descender
//
// the cut version stands proud of the top so it has no coplanar surface to fight with; the
// printed one sits flush in the recess

module _ToolLabel( line_list, cutout, location, is_cutout )
{
    cutout_corner = BinHelperCutoutCorner( cutout, location );

    baseline_y = cutout_corner.y - label_spacing_y - label_font_metrics.nominal.ascent;

    for( i = [ 0 : len( line_list ) - 1 ] )
        translate([
            cutout_corner.x,
            baseline_y - label_font_metrics.interline * i,
            bin_size_vector.z - label_depth
            ])
            CenteredTextLabel(
                line_list[ i ],
                centered_in_area_x = BinHelperCutoutFootprint( cutout ).x,
                depth = is_cutout ? label_depth + DIFFERENCE_CLEARANCE : label_depth,
                font_size = label_font_size,
                font = label_font,
                color = undef
                );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
