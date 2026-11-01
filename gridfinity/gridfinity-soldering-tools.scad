include <../modules/bin-helper.scad>
include <../modules/gridfinity-base.scad>
include <../modules/gridfinity-helpers.scad>
include <../modules/text-label.scad>
include <../modules/utils.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

solder_spool_r = 57.8 / 2;

solder_wick_x = 7.6;
solder_wick_y = 49.6;

// the wick only needs a shallow pocket, not the full depth of the bin
solder_wick_pocket_depth = 25.0;

wire_cleaner_r = 82.4 / 2;

// the wire cleaner only needs a shallow pocket, not the full depth of the bin
wire_cleaner_pocket_depth = 14.0;

solder_sucker_r = 19.1 / 2;

flux_bottle_r = 30.3 / 2;

solder_tip_r = 6.4 / 2;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-bin";
// render_mode = "print-text";
// render_mode = "print-3mf";

bin_color = "white";
label_color = "black";

label_text = "Soldering Tools";
label_font = "Liberation Sans:style=Bold";
// the title is shrunk to fit the width above the wire cleaner, so this is the biggest it can be
label_font_size = 14;
label_depth = 0.5;

// the title is stretched taller than its font to fill the space above the tips
label_stretch_y = 1.15;

// the labels for each pocket, shrunk to fit when they're too big for their pocket
pocket_label_font_size = 6;
pocket_label_margin = 1.5;

cells_z = 1;

// a thin floor left on top of the base so the cutouts don't expose the base's grid pattern
bin_floor_z = 1.2;

clearance = 0.8;

// the thinnest wall allowed between neighboring cutouts, and between the cutouts and the bin's
// edges; it sets the number of cells, then the cutouts are spread out to fill the bin
cutout_spacing = 3;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

// the combined z - a fully gridfinity sized bin
holder_z = cells_z * gf_pitch;

cutout_z = holder_z - GRIDFINITY_BASE_Z - bin_floor_z;

assert(
    wire_cleaner_pocket_depth <= cutout_z && solder_wick_pocket_depth <= cutout_z,
    str( "a pocket is deeper than the bin's ", cutout_z, ": wire cleaner ", wire_cleaner_pocket_depth, ", wick ", solder_wick_pocket_depth )
    );

solder_spool_pocket_r = solder_spool_r + clearance;
solder_wick_pocket_x = solder_wick_x + clearance * 2;
solder_wick_pocket_y = solder_wick_y + clearance * 2;
wire_cleaner_pocket_r = wire_cleaner_r + clearance;
solder_sucker_pocket_r = solder_sucker_r + clearance;
flux_bottle_pocket_r = flux_bottle_r + clearance;
solder_tip_pocket_r = solder_tip_r + clearance;

// the bin is two columns:
//   left:  the wire cleaner, the two extra tips above it, and the label on the bin's top
//   right: the spool, with a row above it of the wick and the solder sucker
//          stacked on the flux bottle
//
// the wire cleaner is wider than two cells, so this takes at least three rows

// keep the label clear of the bin's rounded edges
label_margin = GRIDFINITY_ROUNDING_R;

// the solder sucker sits on top of the flux bottle, sharing a column
flux_stack_x = max( flux_bottle_pocket_r, solder_sucker_pocket_r ) * 2;
flux_stack_y = flux_bottle_pocket_r * 2 + cutout_spacing + solder_sucker_pocket_r * 2;

tools_row_y = max( solder_wick_pocket_y, flux_stack_y );

tools_row_x_list = [ solder_wick_pocket_x, flux_stack_x ];

right_column_width = max(
    solder_spool_pocket_r * 2,
    SumList( tools_row_x_list ) + cutout_spacing * ( len( tools_row_x_list ) - 1 )
    );

columns_min_x = cutout_spacing * 3 + wire_cleaner_pocket_r * 2 + right_column_width;

cells_x = MinGridfinityCells( columns_min_x );

base_x = CalculateGridfinitySize( cells_x );

// the leftover space shared out equally between every gap, edges included
column_gap_x = cutout_spacing + ( base_x - columns_min_x ) / 3;

left_column_x = column_gap_x;
right_column_x = column_gap_x * 2 + wire_cleaner_pocket_r * 2;

// the title is centered across the top of the left column, from the end of the bin's rounded edge to the
// edge of the right column, with a wall's width kept clear at both ends
label_area_x = right_column_x - cutout_spacing - label_margin;
label_text_max_x = label_area_x - cutout_spacing * 2;

label_metrics_size = textmetrics( text = label_text, size = label_font_size, font = label_font ).size;

label_fit_font_size = min( label_font_size, label_font_size * label_text_max_x / label_metrics_size.x );

label_text_y = label_metrics_size.y * label_fit_font_size / label_font_size * label_stretch_y;

// the least room the title needs: clear of the bin's edge above, and a wall away from the tips below
label_strip_y = label_text_y + label_margin + cutout_spacing;

left_column_min_y = cutout_spacing * 3 + wire_cleaner_pocket_r * 2 + solder_tip_pocket_r * 2 + label_strip_y;
right_column_min_y = cutout_spacing * 3 + solder_spool_pocket_r * 2 + tools_row_y;

cells_y = MinGridfinityCells( max( left_column_min_y, right_column_min_y ) );

base_y = CalculateGridfinitySize( cells_y );

column_gap_y = cutout_spacing + ( base_y - right_column_min_y ) / 3;

wire_cleaner_location = [
    left_column_x + wire_cleaner_pocket_r,
    column_gap_y + wire_cleaner_pocket_r
    ];

solder_spool_location = [
    right_column_x + right_column_width / 2,
    column_gap_y + solder_spool_pocket_r
    ];

// the row above the spool: spread across the column's width, each centered in the row's height
tools_row_gap_x = ( right_column_width - SumList( tools_row_x_list ) ) / ( len( tools_row_x_list ) - 1 );
tools_row_offset_y = column_gap_y * 2 + solder_spool_pocket_r * 2;

function ToolsRowOffsetX( i ) = right_column_x + SumTo( tools_row_x_list, i ) + tools_row_gap_x * i;

solder_wick_location = [
    ToolsRowOffsetX( 0 ),
    tools_row_offset_y + ( tools_row_y - solder_wick_pocket_y ) / 2
    ];

flux_stack_center_x = ToolsRowOffsetX( 1 ) + flux_stack_x / 2;

flux_bottle_location = [
    flux_stack_center_x,
    tools_row_offset_y + flux_bottle_pocket_r
    ];

solder_sucker_location = [
    flux_stack_center_x,
    tools_row_offset_y + tools_row_y - solder_sucker_pocket_r
    ];

// the extra tips sit halfway between the wire cleaner and the title's strip
wire_cleaner_top_y = wire_cleaner_location.y + wire_cleaner_pocket_r;
label_offset_y = base_y - label_strip_y;
solder_tip_gap_y = ( label_offset_y - wire_cleaner_top_y - solder_tip_pocket_r * 2 ) / 2;

solder_tip_location_list = [
    for( i = [ 0 : 1 ] )
        [
            left_column_x + CalculateEquallySpacedOffsetRadiuses(
                [ solder_tip_pocket_r, solder_tip_pocket_r ],
                wire_cleaner_pocket_r * 2,
                0,
                i
                ),
            wire_cleaner_top_y + solder_tip_gap_y + solder_tip_pocket_r
            ]
    ];

cutout_list = [
    BinHelperCylinder( wire_cleaner_pocket_r, wire_cleaner_pocket_depth ),
    BinHelperCylinder( solder_spool_pocket_r, cutout_z ),
    BinHelperCube( solder_wick_pocket_x, solder_wick_pocket_y, solder_wick_pocket_depth ),
    BinHelperCylinder( solder_sucker_pocket_r, cutout_z ),
    BinHelperCylinder( flux_bottle_pocket_r, cutout_z ),
    for( i = [ 0 : len( solder_tip_location_list ) - 1 ] )
        BinHelperCylinder( solder_tip_pocket_r, cutout_z )
    ];

cutout_location_list = concat(
    [
        wire_cleaner_location,
        solder_spool_location,
        solder_wick_location,
        solder_sucker_location,
        flux_bottle_location
        ],
    solder_tip_location_list
    );


// the title is centered in the space between the tips and the start of the bin's rounded top edge
title_offset_y = solder_tip_location_list[ 0 ].y + solder_tip_pocket_r;
title_area_y = base_y - label_margin - title_offset_y;

// where the bottoms of the pockets are
pocket_floor_z = holder_z - cutout_z;
wire_cleaner_floor_z = holder_z - wire_cleaner_pocket_depth;
solder_wick_floor_z = holder_z - solder_wick_pocket_depth;

// each pocket is labeled on its own floor, where it's hidden by the tool but shows when the tool is out
function CircleLabelArea( r ) = r * 2 - pocket_label_margin * 2;

pocket_label_list = [
    PocketLabel(
        "Wire Cleaner",
        wire_cleaner_location,
        CircleLabelArea( wire_cleaner_pocket_r ),
        CircleLabelArea( wire_cleaner_pocket_r ),
        floor_z = wire_cleaner_floor_z
        ),
    PocketLabel(
        "Solder",
        solder_spool_location,
        CircleLabelArea( solder_spool_pocket_r ),
        CircleLabelArea( solder_spool_pocket_r )
        ),
    // the wick pocket is long and thin, so its label runs along it
    PocketLabel(
        "Wick",
        solder_wick_location + [ solder_wick_pocket_x / 2, solder_wick_pocket_y / 2 ],
        solder_wick_pocket_y - pocket_label_margin * 2,
        solder_wick_pocket_x - pocket_label_margin * 2,
        rotation = 90,
        floor_z = solder_wick_floor_z
        ),
    PocketLabel(
        "Sucker",
        solder_sucker_location,
        CircleLabelArea( solder_sucker_pocket_r ),
        CircleLabelArea( solder_sucker_pocket_r )
        ),
    PocketLabel(
        "Flux",
        flux_bottle_location,
        CircleLabelArea( flux_bottle_pocket_r ),
        CircleLabelArea( flux_bottle_pocket_r )
        )
    ];

// the tips' pockets are too small for a label, so theirs is on the floor of the wire cleaner's pocket, at
// the top where it's closest to them: "Tips" with a caret under each tip pointing up at it
tips_label_caret_x = textmetrics( text = "^", size = pocket_label_font_size, font = label_font ).size.x;

tips_label_edge_x = max( [ for( tip_location = solder_tip_location_list ) abs( tip_location.x - wire_cleaner_location.x ) ] )
    + tips_label_caret_x / 2;

// the baseline that keeps the top of the carets a margin away from the wire cleaner pocket's edge
tips_label_baseline_y = wire_cleaner_location.y
    + sqrt( pow( wire_cleaner_pocket_r, 2 ) - pow( tips_label_edge_x, 2 ) )
    - pocket_label_margin
    - pocket_label_font_size;

tips_label_center_x = ( solder_tip_location_list[ 0 ].x + solder_tip_location_list[ 1 ].x ) / 2;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    SolderingToolsBin();
    SolderingToolsTextLabel();
}
else if( render_mode == "print-bin" )
{
    SolderingToolsBin();
}
else if( render_mode == "print-text" )
{
    SolderingToolsTextLabel();
}
else if( render_mode == "print-3mf" )
{
    color( bin_color )
        SolderingToolsBin();
    color( label_color )
        SolderingToolsTextLabel();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module SolderingToolsBin()
{
    difference()
    {
        GridfinityBase(
            cells_x,
            cells_y,
            holder_z - GRIDFINITY_BASE_Z,
            round_top = true,
            center = false,
            magnets = GRIDFINITY_BASE_MAGNETS_ALL
            );

        BinHelper(
            bin_x = base_x,
            bin_y = base_y,
            bin_z = holder_z,
            cutout_list = cutout_list,
            cutout_location_list = cutout_location_list
            );

        translate([ 0, 0, DIFFERENCE_CLEARANCE ])
            SolderingToolsTextLabel();
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module SolderingToolsTextLabel()
{
    SolderingToolsTitleTextLabel();
    SolderingToolsPocketTextLabels();
    SolderingToolsTipsTextLabel();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module SolderingToolsTitleTextLabel()
{
    translate([ label_margin, title_offset_y, holder_z - label_depth ])
        scale([ 1, label_stretch_y, 1 ])
            CenteredTextLabel(
                label_text,
                label_area_x,
                title_area_y / label_stretch_y,
                depth = label_depth,
                font_size = label_fit_font_size,
                font = label_font
                );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module SolderingToolsPocketTextLabels()
{
    for( pocket_label = pocket_label_list )
    {
        PocketTextLabel(
            pocket_label[ 0 ],
            pocket_label[ 1 ],
            pocket_label[ 2 ],
            pocket_label[ 3 ],
            pocket_label[ 4 ],
            pocket_label[ 5 ]
            );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module SolderingToolsTipsTextLabel()
{
    translate([ 0, tips_label_baseline_y, wire_cleaner_floor_z - label_depth ])
    {
        translate([ tips_label_center_x, 0, 0 ])
            TextLabel( "Tips", depth = label_depth, font_size = pocket_label_font_size, font = label_font, color = label_color, halign = "center" );

        for( tip_location = solder_tip_location_list )
        {
            translate([ tip_location.x, 0, 0 ])
                TextLabel( "^", depth = label_depth, font_size = pocket_label_font_size, font = label_font, color = label_color, halign = "center" );
        }
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a label centered on the given point, sunk into the floor of the pocket
module PocketTextLabel( text_string, center, area_x, area_y, rotation, floor_z )
{
    translate([ center.x, center.y, floor_z - label_depth ])
        rotate([ 0, 0, rotation ])
            translate([ -area_x / 2, -area_y / 2, 0 ])
                CenteredTextLabel(
                    text_string,
                    area_x,
                    area_y,
                    depth = label_depth,
                    font_size = PocketLabelFontSize( text_string, area_x, area_y ),
                    font = label_font
                    );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

function PocketLabel( text_string, center, area_x, area_y, rotation = 0, floor_z = pocket_floor_z ) =
    [ text_string, center, area_x, area_y, rotation, floor_z ];

// the font size that fits the text in the area: the normal one unless the text is too big
function PocketLabelFontSize( text_string, area_x, area_y ) =
    let( metrics_size = textmetrics( text = text_string, size = pocket_label_font_size, font = label_font ).size )
    min(
        pocket_label_font_size,
        pocket_label_font_size * area_x / metrics_size.x,
        pocket_label_font_size * area_y / metrics_size.y
        );

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
