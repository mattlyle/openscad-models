include <modules/utils.scad>
include <modules/rounded-cube.scad>
include <modules/cord-clip.scad>
include <modules/text-label.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

co2_tank_r = 135 / 2;
n2_tank_r = 150 / 2;
keg_r = 220 / 2;

load_cell_xy = 34.1;
load_cell_z = 8.7;
load_cell_wire_cutout_x = 8.5;

weight_module_x = 34.2;
weight_module_y = 21.3;
weight_module_z = 3.2;
weight_module_pcb_z = 1.7;

// width of the strip along the left and right sides of the board that has the solder pads
weight_module_pads_x = 6.7;

esp32_x = 17.9;
esp32_y = 21.2;
esp32_z = 3.5;
esp32_board_only_z = 2.0;
esp32_pcb_z = 1.3;

// width of the strip along the left and right sides of the board that has the solder pads
esp32_pads_x = 3.0;
esp32_pin_pitch = 2.54;

// measured from the usb end of the board to the center of the first pad
esp32_first_pin_y = 3.0;

// width of the cutout through the side wall for the usb cord, in the base and in the top
usb_cord_x = 10.1;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print-keg-1-base";
// render_mode = "print-keg-1-top";
// render_mode = "print-keg-1-top-text";
// render_mode = "print-3mf-keg-1-top";
// render_mode = "print-keg-2-base";
// render_mode = "print-keg-2-top";
// render_mode = "print-keg-2-top-text";
// render_mode = "print-3mf-keg-2-top";
// render_mode = "print-keg-3-base";
// render_mode = "print-keg-3-top";
// render_mode = "print-keg-3-top-text";
// render_mode = "print-3mf-keg-3-top";
// render_mode = "print-co2-base";
// render_mode = "print-co2-top";
// render_mode = "print-co2-top-text";
// render_mode = "print-3mf-co2-top";
// render_mode = "print-n2-base";
// render_mode = "print-n2-top";
// render_mode = "print-n2-top-text";
// render_mode = "print-3mf-n2-top";
// render_mode = "print-test-ring";
// render_mode = "print-soldering-jig";

top_bottom_fit_clearance = 0.5;

// how much wider the usb cutout in the top is than the one in the base, on each side
top_usb_cord_extra_x = 2;

// extra room around each tank, added to the radius of the whole scale
co2_extra_r = 8;
n2_extra_r = 5;
keg_extra_r = 0;

base_lid_z = 1.2;

// the gap between the top of the rim wall of the base and the height the pads of the top rest at, on
// the load cells. the lid is another top_pad_z higher, which is what min_lid_rim_gap_z is checked
// against. the wall only keeps the top located sideways and carries the lips, so it can stop short
// of the top, and the gap keeps the top from touching it when the plate bends between the load cells
rim_wall_gap_z = 1.6;

// the least the lid may be above the top of the rim wall, which is rim_wall_gap_z plus top_pad_z. if
// the lid bends far enough to touch the wall, some of the weight goes down the wall instead of
// through the load cells. the scale then reads low, and lower the heavier the load. a good scale
// reads about 10,600 counts per lb, so if the counts per lb come out far below that, look here first
min_lid_rim_gap_z = 2;

top_lid_z = 4;
top_wall_z = 6;

// the pads on the underside of the lid are the only part of the top that touches the load cells. each
// is a square centered over the dome on a cell, this tall and this wide. the skirt is this much longer, so its
// bottom edge stays where it was and the lips still meet the ones on the base
top_pad_z = 1;
top_pad_xy = 12;

wall_width = 2;

load_cell_clearance = 0.05;
load_cell_wall_width = 2.0;
load_cell_wall_z = 5.0;
load_cell_offset_y = 5;
load_cell_angle_list = [ 45, 135, 225, 315 ];

// the dome on top of each load cell, which is its highest point and where the load goes in. it is
// centered side to side, and its center is this far from the edge the wires come out of, which faces
// the center of the scale. the rivet heads on either side of it are 2+ mm lower, so a flat pad only
// ever touches the dome
load_cell_dome_y = 13;
load_cell_dome_d = 5;
load_cell_ring_thickness = 4.0;

// each load cell sits on a ring this tall, and the floor inside the ring is cut down by the pocket, so the
// rivet heads under the middle of the cell, which stick out this far below its frame (measured), have
// room to move down as the cell bends. if they touch the floor, the load goes into the base instead of
// through the cell, and the scale reads low, lower the heavier the load
load_cell_ring_z = 1.4;
load_cell_floor_pocket_z = 0.4;
load_cell_rivet_z = 0.93;
min_load_cell_rivet_clearance = 0.75;
load_cell_clip_xy = 2.0;
load_cell_clip_z = 1.4;
load_cell_rounding_r = 5.0;
load_cell_wire_hook_spacing = 6;
load_cell_wire_hook_x = 4.0;
load_cell_wire_hook_z = 1.0;

weight_module_clearance = 0.1;
weight_module_wall_width = 2.0;
weight_module_wall_z = 5.0;
weight_module_corner_length = 2;

// space between the weight module holder and each of its cord clips
weight_module_cord_clip_gap = 2;

// extra room around the cord in a cord clip
cord_clip_clearance = 0.2;

// how much farther the arm of a cord hook reaches past the cord
cord_hook_arm_extra = 1;

// how far the arm of a cord hook is tilted up from its post, so it isn't a flat overhang to print
cord_hook_arm_angle = 30;

// the side wire hooks are in pairs around the rim, one on each side of 12, 3 and 9 o'clock, so they
// stay clear of the alignment guides there. this is how far each hook of a pair is turned from it
side_wire_hook_angle_list = [ -90, 0, 90 ];
side_wire_hook_spread_angle = 15;

// how far in from the rim the outer face of the side wire hooks is, so they follow the rim out when
// the scale is bigger
side_wire_hook_rim_gap = 10.5;

// how wide the cord hooks are, along the cord
cord_hook_width = 4;

// the dual cord clips are two hooks, one on each side of the cord, with their arms reaching toward
// each other. this is the space between the tips of the arms
dual_cord_hook_gap = 3.6;

// how thick the arms of the cord hooks are. thinner than the posts, so the hooks stay low
cord_hook_arm_thickness = 1.2;

weight_module_offset_z = 1.0;

esp32_clearance = 0.2;
esp32_wall_width = 2.0;
esp32_wall_z = 5.0;

// height of the riser pad under the board, and the depth of the wells under the solder points
esp32_offset_z = 1.0;

esp32_extra_y = 1.1;

// how far the usb end of the board sticks out past the inside of the base wall, into the cutout
esp32_poke_y = 1.0;

// the angle around the center from the lower left load cell to the ESP32 and its cord. midway between
// the two lower cells is 45, and less moves it toward the left cell, leaving more room on its right
// for the wifi antenna
esp32_angle_from_left_cell = 36;

// the pads that get wired, counted from the usb end starting at 0, the same on both sides: D1 and
// D2 on one side, GND and 3V3 on the other
esp32_wired_pin_list = [ 1, 2 ];
esp32_pin_cutout_margin = 2.0;

// width of the cutout in the back wall, centered, for the antenna cable
esp32_antenna_cutout_x = 4.0;

esp32_clip_xy = 3.0;
esp32_clip_z = 1.8;

// the alignment guides: a pair of ribs on the inside of the base wall, and a tongue on the top that
// drops between them, so the top can only slide alignment_guide_clearance each way. at 12, 3 and 9
// o'clock
alignment_guide_length = 5;
alignment_guide_width = 2.0;
alignment_guide_clearance = 0.5;
alignment_guide_angle_list = [ -90, 0, 90 ];

// how far the rim of the base is moved in from where the top would have it, so the lips that hold
// the two together can pass each other. the top stays the same size
base_inset_r = 1.8;

// the retention lips: small wedges that catch if the top is lifted off the base. one on the outside
// of the base wall, and one on the inside of the skirt of the top, lower down. at 2, 6 and 10 o'clock,
// so none is at 12 o'clock
retention_lip_angle_list = [ 60, 180, 300 ];

// how wide each lip is along the rim. narrow enough that the one at 6 o'clock stays clear of the usb
// cutout in the top on the CO2 scale
retention_lip_width = 8;

// how far the tip of each lip stays from the wall it passes, so the top can slide without the lips
// touching
retention_lip_clearance = 0.8;

// how much shorter the lip on the top is than the one on the base. the top lip is cut off at the tip,
// and its sloped face stays where it was, so this only lowers how far the two lips overlap, which is
// how far the skirt has to flex to snap on
top_retention_lip_trim = 0.3;

// how far the top can lift off the cells before the lips catch
retention_lip_gap_z = 1.5;

// the flat face on the tip of each lip, so the tip isn't a sharp edge
retention_lip_tip_z = 0.4;

// the test ring is a top cut down to a ring with the same pads, centered over them, so you can see
// where the pads press on the load cells
test_ring_width = 18;
test_ring_z = 6;
test_ring_label_font_size = 8;
test_ring_label_offset_y = 1;

soldering_jig_base_x = 100;
soldering_jig_base_y = 100;
soldering_jig_base_z = 3;
soldering_jig_base_rounding_r = 5;
soldering_jig_stand_r = 6;
soldering_jig_stand_z = 45;
soldering_jig_arm_clearance = 0.2;
soldering_jig_arm_width = 2;
soldering_jig_esp32_arm_x = 2.25;
soldering_jig_esp32_arm_y = 10;
soldering_jig_weightmodule_arm_x = 2.10;
soldering_jig_weightmodule_arm_y = 8;

// how far each holder is moved out from the center of the stand, so the boards don't touch
soldering_jig_extension_x = 10;

// degrees each side of the crossbar is tilted up at its free end, so the boards slide back
soldering_jig_tilt = 10;

soldering_jig_gusset_width = 12;

// height of the ridge behind each board that stops it sliding off the end, toward the stand
soldering_jig_stop_z = 1;

// space between the front edge of the base and the version label
soldering_jig_label_offset_y = 5;

soldering_jib_alligator_clip_r = 3.0 / 2;
soldering_jib_alligator_clip_z = 15;
soldering_jib_alligator_clip_spacing_x = 40;

top_color = "white";
label_color = "black";

keg_1_label = "Keg 1";
keg_2_label = "Keg 2";
keg_3_label = "Keg 3";
co2_tank_label = "CO₂";
n2_tank_label = "N₂";

label_font ="Liberation Sans:style=Bold";
label_font_size_top = 40;
label_font_size_bottom = 10;
label_depth = 0.5;
label_area_x = 40;
label_area_y = 12;
version_font_size = 10;

// space between the weight module holder and the label above it, and the version below it
base_label_gap_y = 2;

// the build script passes in the real version when it renders, so leave this as a placeholder
BUILD_SCRIPT_VERSION = "vXX";

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 512;

top_z = top_lid_z + top_pad_z + top_wall_z;

load_cell_holder_xy = load_cell_xy + ( load_cell_wall_width + load_cell_clearance ) * 2;

// the opening inside the ring a load cell sits on, which the floor pocket is cut under
load_cell_center_cutout_xy = load_cell_xy + load_cell_clearance * 2 - load_cell_ring_thickness * 2;

load_cell_rivet_clearance = load_cell_ring_z + load_cell_floor_pocket_z - load_cell_rivet_z;

assert(
    load_cell_rivet_clearance >= min_load_cell_rivet_clearance,
    str(
        "the rivets under the load cells are only ", load_cell_rivet_clearance, " mm above the floor, and need ",
        min_load_cell_rivet_clearance, " mm, or they touch it and the scale reads low"
        )
    );

assert( load_cell_floor_pocket_z < base_lid_z, "the floor pocket under the load cells cuts through the floor" );

// from the edge of a load cell holder toward the center of the scale to the center of the cell's dome
load_cell_dome_holder_y = load_cell_wall_width + load_cell_clearance + load_cell_dome_y;

// from the middle of the cord to the post of a cord hook, which is where the hooks are placed from
cord_hook_inner_x = load_cell_wire_hook_x / 2 + cord_clip_clearance;

co2_scale_r = co2_tank_r + co2_extra_r;
n2_scale_r = n2_tank_r + n2_extra_r;
keg_scale_r = keg_r + keg_extra_r;

top_usb_cord_x = usb_cord_x + top_usb_cord_extra_x * 2;

// the load cells are 90 degrees apart, so midway between two of them is 45 from each. the ESP32 and
// its cord cutouts are turned this far from midway, toward the left cell
load_cell_midway_angle = 90 / 2;
esp32_turn_angle = load_cell_midway_angle - esp32_angle_from_left_cell;

// the height the pads of the top rest at, on the load cells
top_rest_z = base_lid_z + load_cell_ring_z + load_cell_z;

// the height of the rim wall of the base
base_z = top_rest_z - rim_wall_gap_z;

// how far the lid is above the top of the rim wall, with the pads holding it up
lid_rim_gap_z = rim_wall_gap_z + top_pad_z;

assert(
    lid_rim_gap_z >= min_lid_rim_gap_z,
    str(
        "the lid is only ", lid_rim_gap_z, " mm above the rim wall, and has to be at least ",
        min_lid_rim_gap_z, " mm, or it can touch the wall and carry weight past the load cells"
        )
    );

// the bottom edge of the skirt of the top, resting on the cells
skirt_bottom_z = top_rest_z - top_wall_z;

// the space between the wall of the base and the skirt of the top, and how far each lip reaches
// across it. the lips overlap by twice their length less the space
rim_gap = top_bottom_fit_clearance + base_inset_r;

// the top can slide sideways until its skirt meets the base wall, which is rim_gap. the pads have to
// stay over the domes even then
assert(
    top_pad_xy / 2 >= rim_gap + load_cell_dome_d / 2,
    str(
        "the pads are too small to stay over the load cell domes when the top slides ", rim_gap,
        " mm, so they have to be at least ", ( rim_gap + load_cell_dome_d / 2 ) * 2, " mm wide"
        )
    );

// the guides let the top slide alignment_guide_clearance in x and in y, which is at most that times
// sqrt( 2 ) in any direction, so a lip must never be closer than that to the wall it passes
assert(
    retention_lip_clearance > alignment_guide_clearance * sqrt( 2 ),
    "the alignment guides let the top slide far enough for the retention lips to rub"
    );

retention_lip_length = rim_gap - retention_lip_clearance;
top_retention_lip_length = retention_lip_length - top_retention_lip_trim;

// where the sloped underside of the lip on the base starts at the wall. it is higher than the lip
// on the top by what keeps retention_lip_gap_z between the two sloped faces
base_lip_z = skirt_bottom_z
    + retention_lip_tip_z
    + retention_lip_length
    - rim_gap
    + retention_lip_gap_z;

esp32_holder_x = esp32_x
    + esp32_wall_width * 2
    + esp32_clearance * 2;
esp32_holder_y = esp32_y
    + esp32_wall_width * 2
    + esp32_clearance * 2;

weight_module_holder_x =
    weight_module_x
    + weight_module_wall_width * 2
    + weight_module_clearance * 2;
weight_module_holder_y =
    weight_module_y
    + weight_module_wall_width * 2
    + weight_module_clearance * 2;

// from the center to the middle of the label above the weight module holder, and of the version below
base_label_center_y = weight_module_holder_y / 2 + base_label_gap_y + label_area_y / 2;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    // keg row
    PreviewRow( keg_scale_r, keg_1_label, true );

    // co2 tank row
    translate([ 0, 250, 0 ])
        PreviewRow( co2_scale_r, co2_tank_label, false );

    // n2 tank row
    translate([ 0, 500, 0 ])
        PreviewRow( n2_scale_r, n2_tank_label, false );

    // test top row
    translate([ 0, -250, 0 ])
        PreviewTestRingRow( keg_scale_r, keg_2_label, true );

    // soldering jig, below the test top row
    translate([ 0, -500, 0 ])
        SolderingJig();
}
else if( render_mode == "print-keg-1-base" )
{
    ScaleBase( keg_scale_r, keg_1_label, true );
}
else if( render_mode == "print-keg-1-top" )
{
    ScaleTop( keg_scale_r, keg_1_label );
}
else if( render_mode == "print-keg-1-top-text" )
{
    _ScaleTopLabel( keg_1_label );
}
else if( render_mode == "print-3mf-keg-1-top" )
{
    color( top_color )
        ScaleTop( keg_scale_r, keg_1_label );

    color( label_color )
        _ScaleTopLabel( keg_1_label );
}
else if( render_mode == "print-keg-2-base" )
{
    ScaleBase( keg_scale_r, keg_2_label, true );
}
else if( render_mode == "print-keg-2-top" )
{
    ScaleTop( keg_scale_r, keg_2_label );
}
else if( render_mode == "print-keg-2-top-text" )
{
    _ScaleTopLabel( keg_2_label );
}
else if( render_mode == "print-3mf-keg-2-top" )
{
    color( top_color )
        ScaleTop( keg_scale_r, keg_2_label );

    color( label_color )
        _ScaleTopLabel( keg_2_label );
}
else if( render_mode == "print-keg-3-base" )
{
    ScaleBase( keg_scale_r, keg_3_label, true );
}
else if( render_mode == "print-keg-3-top" )
{
    ScaleTop( keg_scale_r, keg_3_label );
}
else if( render_mode == "print-keg-3-top-text" )
{
    _ScaleTopLabel( keg_3_label );
}
else if( render_mode == "print-3mf-keg-3-top" )
{
    color( top_color )
        ScaleTop( keg_scale_r, keg_3_label );

    color( label_color )
        _ScaleTopLabel( keg_3_label );
}
else if( render_mode == "print-co2-base" )
{
    ScaleBase( co2_scale_r, co2_tank_label, false );
}
else if( render_mode == "print-co2-top" )
{
    ScaleTop( co2_scale_r, co2_tank_label );
}
else if( render_mode == "print-co2-top-text" )
{
    _ScaleTopLabel( co2_tank_label );
}
else if( render_mode == "print-3mf-co2-top" )
{
    color( top_color )
        ScaleTop( co2_scale_r, co2_tank_label );

    color( label_color )
        _ScaleTopLabel( co2_tank_label );
}
else if( render_mode == "print-n2-base" )
{
    ScaleBase( n2_scale_r, n2_tank_label, false );
}
else if( render_mode == "print-n2-top" )
{
    ScaleTop( n2_scale_r, n2_tank_label );
}
else if( render_mode == "print-n2-top-text" )
{
    _ScaleTopLabel( n2_tank_label );
}
else if( render_mode == "print-3mf-n2-top" )
{
    color( top_color )
        ScaleTop( n2_scale_r, n2_tank_label );

    color( label_color )
        _ScaleTopLabel( n2_tank_label );
}
else if( render_mode == "print-test-ring" )
{
    TestRing( keg_scale_r, keg_2_label );
    // TestRing( co2_scale_r, co2_tank_label );
    // TestRing( n2_scale_r, n2_tank_label );
}
else if( render_mode == "print-soldering-jig" )
{
    SolderingJig();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the assembled scale, then the base and the top as they print
module PreviewRow( scale_r, label, use_cord_clips )
{
    ScaleBase( scale_r, label, use_cord_clips );

    // translate([ 0, 0, 18 ])
    translate([ 0, 0, 30 ])
        rotate([ 0, 180, 0 ])
        {
            ScaleTop( scale_r, label );

            color( label_color )
                _ScaleTopLabel( label );
        }

    translate([ 250, 0, 0 ])
        ScaleBase( scale_r, label, use_cord_clips );

    translate([ 500, 0, 0 ])
    {
        ScaleTop( scale_r, label );

        color( label_color )
            _ScaleTopLabel( label );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module PreviewTestRingRow( scale_r, label, use_cord_clips )
{
    ScaleBase( scale_r, label, use_cord_clips );

    // translate([ 0, 0, 18 ])
    translate([ 0, 0, 30 ])
        rotate([ 0, 180, 0 ])
            TestRing( scale_r, label );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module ScaleBase( top_r, label, use_cord_clips )
{
    // the base is smaller than the top by base_inset_r, which makes room for the retention lips
    scale_r = top_r - base_inset_r;

    // the side wire hooks stand in from the rim, with their openings toward it. this is the distance
    // from the center to their outer face, which is the tip of the arm
    side_wire_hook_outer_r = scale_r - side_wire_hook_rim_gap;

    // from the middle of the cord to the outer face of those hooks
    side_wire_hook_outer_y = cord_hook_inner_x + cord_hook_arm_extra;

    difference()
    {
        // full base
        cylinder(
            r = scale_r + wall_width,
            h = base_z
            );
        
        // cut out the inside
        translate([ 0, 0, base_lid_z ])
            cylinder(
                r = scale_r,
                h = base_z
                );

        // cut out the cord, turned toward the left cell with the ESP32
        rotate([ 0, 0, -esp32_turn_angle ])
            translate([
                -usb_cord_x / 2,
                -scale_r - wall_width,
                base_lid_z
                ])
                cube([
                    usb_cord_x,
                    wall_width * 2,
                    base_z - base_lid_z + DIFFERENCE_CLEARANCE
                    ]);

        // pockets in the floor under the middle of each load cell, for the rivets
        for( i = load_cell_angle_list )
            rotate([ 0, 0, i ])
                translate([
                    -load_cell_holder_xy / 2 + load_cell_wall_width + load_cell_ring_thickness,
                    scale_r - load_cell_holder_xy - load_cell_offset_y + load_cell_wall_width + load_cell_ring_thickness,
                    base_lid_z - load_cell_floor_pocket_z
                    ])
                    cube([
                        load_cell_center_cutout_xy,
                        load_cell_center_cutout_xy,
                        load_cell_floor_pocket_z + DIFFERENCE_CLEARANCE
                        ]);
    }

    // add back the load cell holders
    for( i = load_cell_angle_list )
    {
        rotate([ 0, 0, i ])
            translate([
                -load_cell_holder_xy / 2,
                scale_r - load_cell_holder_xy - load_cell_offset_y,
                base_lid_z - DIFFERENCE_CLEARANCE
                ])
                _LoadCellHolder( use_cord_clips );
    }

    // add back the ESP32 holder, with the usb end of the board poking into the cord cutout. the
    // board is wider than the cutout, so the holder is clipped at the inside of the wall. turned
    // toward the left cell, around the center
    rotate([ 0, 0, -esp32_turn_angle ])
        intersection()
        {
            translate([
                -esp32_holder_x / 2,
                -scale_r - esp32_poke_y - esp32_wall_width - esp32_clearance,
                base_lid_z - DIFFERENCE_CLEARANCE
                ])
                _ESP32Holder();

            translate([ -esp32_holder_x, -scale_r, 0 ])
                cube([ esp32_holder_x * 2, scale_r, base_z ]);
        }

    // add back the weight module holder, dead center
    translate([
        -weight_module_holder_x / 2,
        -weight_module_holder_y / 2,
        base_lid_z - DIFFERENCE_CLEARANCE
        ])
        _WeightModuleHolder();

    // a pair of cord hooks to the left and to the right of the weight module holder, standing on
    // either side of the cord. the cord runs through them side to side, level with the middle of
    // the holder
    for( side = [ -1, 1 ] )
        translate([
            side * ( weight_module_holder_x / 2 + weight_module_cord_clip_gap ),
            0,
            base_lid_z - DIFFERENCE_CLEARANCE
            ])
            rotate([ 0, 0, -side * 90 ])
                _DualCordHooks();

    // side wire hooks, a pair around each alignment guide
    for( i = side_wire_hook_angle_list, side = [ -1, 1 ] )
        rotate([ 0, 0, i + side * side_wire_hook_spread_angle ])
            translate([
                -cord_hook_width / 2,
                side_wire_hook_outer_r - side_wire_hook_outer_y,
                base_lid_z - DIFFERENCE_CLEARANCE
                ])
                rotate([ 0, 0, -90 ])
                    _CordHook();

    // alignment guides, a pair of ribs on each side of where the tongue on the top drops in
    for( i = alignment_guide_angle_list )
        for( side = [ -1, 1 ] )
            rotate([ 0, 0, i ])
                translate([
                    side * ( alignment_guide_width + alignment_guide_clearance ) - alignment_guide_width / 2,
                    scale_r - alignment_guide_length,
                    base_lid_z - DIFFERENCE_CLEARANCE
                    ])
                    cube([
                        alignment_guide_width,
                        alignment_guide_length + DIFFERENCE_CLEARANCE,
                        base_z - base_lid_z + DIFFERENCE_CLEARANCE
                        ]);

    // raised label on the floor, centered above the weight module holder
    translate([
        -label_area_x / 2,
        base_label_center_y - label_area_y / 2,
        base_lid_z - DIFFERENCE_CLEARANCE
        ])
        CenteredTextLabel(
            label,
            centered_in_area_x = label_area_x,
            centered_in_area_y = label_area_y,
            depth = label_depth + DIFFERENCE_CLEARANCE,
            font_size = label_font_size_bottom,
            font = label_font,
            color = undef
            );

    // raised version on the floor, centered below the weight module holder, facing the same way
    translate([
        0,
        -base_label_center_y,
        base_lid_z - DIFFERENCE_CLEARANCE
        ])
        _VersionLabel( label_depth + DIFFERENCE_CLEARANCE );

    // lips on the outside of the wall, that catch the top if it is lifted off
    for( a = retention_lip_angle_list )
        rotate([ 0, 0, a ])
            _BaseRetentionLip( scale_r + wall_width );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module ScaleTop( scale_r, label )
{
    difference()
    {
        // full base
        cylinder(
            r = scale_r + wall_width * 2 + top_bottom_fit_clearance,
            h = top_z
            );
        
        // cut out the inside
        translate([ 0, 0, top_lid_z ])
            cylinder(
                r = scale_r + wall_width + top_bottom_fit_clearance,
                h = top_z
                );

        // cut out the cord, starting outside the skirt so nothing is left of it. turned the other
        // way from the base, because the top is flipped over to go on
        rotate([ 0, 0, esp32_turn_angle ])
            translate([
                -top_usb_cord_x / 2,
                -scale_r - wall_width * 2 - top_bottom_fit_clearance - DIFFERENCE_CLEARANCE,
                top_lid_z
                ])
                cube([
                    top_usb_cord_x,
                    wall_width * 2 + DIFFERENCE_CLEARANCE,
                    top_z - top_lid_z + DIFFERENCE_CLEARANCE
                    ]);

        // inset the label into the face that prints on the bed
        _ScaleTopLabel( label, is_cutout = true );
    }

    // raised version, dead center on the underside
    translate([ 0, 0, top_lid_z - DIFFERENCE_CLEARANCE ])
        _VersionLabel( label_depth + DIFFERENCE_CLEARANCE );

    // pads on the underside, so the top rests on the cells and nowhere else
    translate([ 0, 0, top_lid_z ])
        _TopPads( scale_r );

    // alignment guide tongues, down to the bottom edge of the skirt
    translate([ 0, 0, top_lid_z ])
        _AlignmentGuideTongues( scale_r - base_inset_r, top_pad_z + top_wall_z );

    // lips on the inside of the skirt, that catch the lips on the base if the top is lifted off.
    // they are modeled where the top sits on the base, then flipped to the way the top is modeled
    for( a = retention_lip_angle_list )
        rotate([ 0, 0, a ])
            translate([ 0, 0, top_rest_z + top_pad_z + top_lid_z ])
                mirror([ 0, 0, 1 ])
                    _TopRetentionLip( scale_r + wall_width + top_bottom_fit_clearance );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module TestRing( scale_r, label )
{
    // centered over the pads
    test_ring_r = _TopPadCenterR( scale_r ) + test_ring_width / 2;

    difference()
    {
        cylinder(
            r = test_ring_r,
            h = test_ring_z
            );

        translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
            cylinder(
                r = test_ring_r - test_ring_width,
                h = test_ring_z + DIFFERENCE_CLEARANCE * 2
                );

        // inset the label into the face that prints on the bed, centered across the ring at the top
        translate([
            0,
            test_ring_r - test_ring_width / 2 - test_ring_label_offset_y,
            0
            ])
            _ScaleTopLabel(
                label,
                is_cutout = true,
                font_size = test_ring_label_font_size
                );

        // inset the version in the same face, at the bottom of the ring. mirrored like the label
        translate([
            0,
            -( test_ring_r - test_ring_width / 2 - test_ring_label_offset_y ),
            -DIFFERENCE_CLEARANCE
            ])
            mirror([ 1, 0, 0 ])
                _VersionLabel( label_depth + DIFFERENCE_CLEARANCE );
    }

    // an arm out to the base wall at each alignment guide, as thick as the ring, with a tongue on the
    // end that drops between the ribs on the base as far as the one on the top does
    base_r = scale_r - base_inset_r;
    for( i = alignment_guide_angle_list )
        rotate([ 0, 0, i ])
            translate([
                -alignment_guide_width / 2,
                test_ring_r - DIFFERENCE_CLEARANCE,
                0
                ])
                cube([
                    alignment_guide_width,
                    base_r - alignment_guide_clearance - test_ring_r + DIFFERENCE_CLEARANCE,
                    test_ring_z
                    ]);

    translate([ 0, 0, test_ring_z ])
    {
        _TopPads( scale_r );
        _AlignmentGuideTongues( base_r, top_pad_z + top_wall_z );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the distance from the center to the middle of each pad on the top, which is over the dome on a load cell
function _TopPadCenterR( scale_r ) =
    scale_r
    - base_inset_r
    - load_cell_offset_y
    - load_cell_holder_xy
    + load_cell_dome_holder_y;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the pads that rest on the load cells, standing up from z = 0 on a part that is modeled upside down.
// the cells are the same flipped over, so they need no mirroring
module _TopPads( scale_r )
{
    for( i = load_cell_angle_list )
        rotate([ 0, 0, i ])
            translate([
                -top_pad_xy / 2,
                _TopPadCenterR( scale_r ) - top_pad_xy / 2,
                -DIFFERENCE_CLEARANCE
                ])
                cube([ top_pad_xy, top_pad_xy, top_pad_z + DIFFERENCE_CLEARANCE ]);
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// centered in the top. mirrored because the top is modeled upside down, so it reads correctly once
// the top is flipped over the base. the cut version stands proud of the face so it has no coplanar
// surface to fight with; the printed one sits flush in the recess
module _ScaleTopLabel( label, is_cutout = false, font_size = label_font_size_top )
{
    offset_z = is_cutout ? -DIFFERENCE_CLEARANCE : 0;
    depth_choice = is_cutout ? label_depth + DIFFERENCE_CLEARANCE : label_depth;

    mirror([ 1, 0, 0 ])
        translate([ -label_area_x / 2, -label_area_y / 2, offset_z ])
            CenteredTextLabel(
                label,
                centered_in_area_x = label_area_x,
                centered_in_area_y = label_area_y,
                depth = depth_choice,
                font_size = font_size,
                font = label_font,
                color = undef
                );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the version the build script stamped into the model, centered on the origin
module _VersionLabel( depth )
{
    translate([
        -label_area_x / 2,
        -label_area_y / 2,
        0
        ])
        CenteredTextLabel(
            BUILD_SCRIPT_VERSION,
            centered_in_area_x = label_area_x,
            centered_in_area_y = label_area_y,
            depth = depth,
            font_size = version_font_size,
            font = label_font,
            color = undef
            );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the tongues of the alignment guides, hanging this deep from z = 0 on a part that is modeled upside
// down, and ending alignment_guide_clearance short of the inside of the base wall at base_r
module _AlignmentGuideTongues( base_r, depth )
{
    for( i = alignment_guide_angle_list )
        rotate([ 0, 0, i ])
            translate([
                -alignment_guide_width / 2,
                base_r - alignment_guide_length,
                -DIFFERENCE_CLEARANCE
                ])
                cube([
                    alignment_guide_width,
                    alignment_guide_length - alignment_guide_clearance,
                    depth + DIFFERENCE_CLEARANCE
                    ]);
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a cord hook at the size used on the scale, with its post on the +x side and the cord along y
module _CordHook()
{
    CordHook(
        cord_width = load_cell_wire_hook_x,
        cord_z = load_cell_wire_hook_z,
        wall_thickness = load_cell_wall_width,
        length = cord_hook_width,
        show_preview = false,
        clearance = cord_clip_clearance,
        arm_extra = cord_hook_arm_extra,
        arm_angle = cord_hook_arm_angle,
        arm_thickness = cord_hook_arm_thickness
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// two cord hooks on either side of the cord, with their arms reaching toward each other and a gap
// between the tips. the cord runs along y, centered on x. low, just over the thickness of the wires
module _DualCordHooks()
{
    for( angle = [ 0, 180 ] )
        translate([ 0, angle / 180 * cord_hook_width, 0 ])
            rotate([ 0, 0, angle ])
                translate([
                    dual_cord_hook_gap / 2 + cord_hook_inner_x + cord_hook_arm_extra,
                    0,
                    0
                    ])
                    _CordHook();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// a lip swept along the rim, centered on 12 o'clock and retention_lip_width wide. the profile is a
// list of [ radius, z ] points
module _RetentionLip( profile, rim_r )
{
    span = retention_lip_width / rim_r * 180 / PI;

    rotate([ 0, 0, 90 - span / 2 ])
        rotate_extrude( angle = span )
            polygon( profile );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the lip on the outside of the base wall. the underside slopes up and out, so it prints without
// support, and the top is a ramp that lets the skirt of the top slide over it
module _BaseRetentionLip( wall_outer_r )
{
    tip_top_z = base_lip_z + retention_lip_length + retention_lip_tip_z;

    // the ramp on top of the lip has to be steep enough, about 30 degrees or more, for the skirt of
    // the top to slide over it. if the wall is lowered too far, lower the lips by making the skirt
    // of the top longer (top_wall_z)
    assert(
        base_z - tip_top_z >= retention_lip_length * tan( 30 ),
        "the wall is too low for the ramp on the lip on the base"
        );

    _RetentionLip(
        [
            [ wall_outer_r - wall_width / 2, base_lip_z ],
            [ wall_outer_r, base_lip_z ],
            [ wall_outer_r + retention_lip_length, base_lip_z + retention_lip_length ],
            [ wall_outer_r + retention_lip_length, tip_top_z ],
            [ wall_outer_r, base_z ],
            [ wall_outer_r - wall_width / 2, base_z ]
        ],
        wall_outer_r
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the lip on the inside of the skirt of the top, at the bottom edge of the skirt. the face that
// catches the lip on the base slopes up and out, parallel to the underside of that lip. modeled
// where the top sits on the base. the lip is shorter than the one on the base by
// top_retention_lip_trim, so the tip is cut off square and the sloped face stays in line with the one on
// the base
module _TopRetentionLip( skirt_inner_r )
{
    root_z = skirt_bottom_z + retention_lip_tip_z + retention_lip_length;
    tip_z = root_z - top_retention_lip_length;

    _RetentionLip(
        [
            [ skirt_inner_r + wall_width / 2, skirt_bottom_z ],
            [ skirt_inner_r - top_retention_lip_length, skirt_bottom_z ],
            [ skirt_inner_r - top_retention_lip_length, tip_z ],
            [ skirt_inner_r, root_z ],
            [ skirt_inner_r + wall_width / 2, root_z ]
        ],
        skirt_inner_r
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module _LoadCellHolder( use_cord_clips )
{
    difference()
    {
        cube([
            load_cell_holder_xy,
            load_cell_holder_xy,
            load_cell_wall_z
            ]);

        // remove above the load cell ring
        translate([
            load_cell_wall_width,
            load_cell_wall_width,
            load_cell_ring_z
            ])
            RoundedCube(
                load_cell_xy + load_cell_clearance * 2,
                load_cell_xy + load_cell_clearance * 2,
                load_cell_wall_z,
                load_cell_rounding_r,
                round_top = false,
                round_bottom = false
                );

        // remove the extra material below the center of the load cell
        translate([
            load_cell_wall_width + load_cell_ring_thickness,
            load_cell_wall_width + load_cell_ring_thickness,
            -DIFFERENCE_CLEARANCE
            ])
            cube([
                load_cell_center_cutout_xy,
                load_cell_center_cutout_xy,
                load_cell_wall_z
                ]);

        // cut out the wire channel
        translate([
            ( load_cell_holder_xy - load_cell_wire_cutout_x ) / 2,
            -DIFFERENCE_CLEARANCE,
            -DIFFERENCE_CLEARANCE
            ])
            cube([
                load_cell_wire_cutout_x,
                load_cell_wall_width + DIFFERENCE_CLEARANCE * 2,
                load_cell_wall_z + DIFFERENCE_CLEARANCE * 2
                ]);
    }

    // top-left clip
    translate([
        0,
        load_cell_holder_xy - load_cell_wall_z - load_cell_clip_xy,
        load_cell_wall_z
        ])
        cube([
            load_cell_wall_z + load_cell_clip_xy,
            load_cell_wall_z + load_cell_clip_xy,
            load_cell_clip_z
            ]);

    // top-right clip
    translate([
        load_cell_holder_xy - load_cell_wall_z - load_cell_clip_xy,
        load_cell_holder_xy - load_cell_wall_z - load_cell_clip_xy,
        load_cell_wall_z
        ])
        cube([
            load_cell_wall_z + load_cell_clip_xy,
            load_cell_wall_z + load_cell_clip_xy,
            load_cell_clip_z
            ]);

    // dual cord clips to pin the wire down, centered below the wire channel, with the spacing
    // between them and the wall
    if( use_cord_clips )
    {
        translate([
            load_cell_holder_xy / 2,
            -load_cell_wire_hook_spacing - cord_hook_width,
            0
            ])
            _DualCordHooks();
    }

    if( render_mode == "preview" )
    {
        %translate([
            load_cell_wall_width + load_cell_clearance,
            load_cell_wall_width + load_cell_clearance,
            load_cell_ring_z
            ])
            RoundedCube(
                load_cell_xy,
                load_cell_xy,
                load_cell_z,
                load_cell_rounding_r,
                round_top = false,
                round_bottom = false
            );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module _WeightModuleHolder()
{
    cavity_x = weight_module_x + weight_module_clearance * 2;
    cavity_y = weight_module_y + weight_module_clearance * 2;

    difference()
    {
        cube([
            weight_module_holder_x,
            weight_module_holder_y,
            weight_module_wall_z
            ]);

        translate([
            weight_module_wall_width,
            weight_module_wall_width,
            -DIFFERENCE_CLEARANCE
            ])
            cube([
                cavity_x,
                cavity_y,
                weight_module_wall_z + DIFFERENCE_CLEARANCE * 2
                ]);

        // cut out the left and right walls, leaving only the corners
        for( x = [
            -DIFFERENCE_CLEARANCE,
            weight_module_holder_x - weight_module_wall_width - DIFFERENCE_CLEARANCE
            ] )
            translate([
                x,
                weight_module_wall_width + weight_module_corner_length,
                -DIFFERENCE_CLEARANCE
                ])
                cube([
                    weight_module_wall_width + DIFFERENCE_CLEARANCE * 2,
                    cavity_y - weight_module_corner_length * 2,
                    weight_module_wall_z + DIFFERENCE_CLEARANCE * 2
                    ]);
    }

    // pad that raises the board, left out under the solder pads on the left and right
    translate([
        weight_module_wall_width + weight_module_clearance + weight_module_pads_x,
        weight_module_wall_width,
        0
        ])
        cube([
            weight_module_x - weight_module_pads_x * 2,
            cavity_y,
            weight_module_offset_z
            ]);

    if( render_mode == "preview" )
    {
        %translate([
            weight_module_wall_width + weight_module_clearance,
            weight_module_wall_width + weight_module_clearance,
            weight_module_offset_z
            ])
            cube([ weight_module_x, weight_module_y, weight_module_z ]);
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the usb end of the board faces -y, toward the cord, and is left open. the board sits on a pad
module _ESP32Holder()
{
    cavity_x = esp32_x
        + esp32_clearance * 2;
    cavity_y = esp32_y
        + esp32_extra_y
        + esp32_clearance * 2;

    difference()
    {
        cube([
            esp32_holder_x,
            esp32_holder_y,
            esp32_wall_z
            ]);

        translate([
            esp32_wall_width,
            esp32_wall_width,
            -DIFFERENCE_CLEARANCE
            ])
            cube([
                cavity_x,
                cavity_y,
                esp32_wall_z + DIFFERENCE_CLEARANCE * 2
                ]);

        // open the usb end
        translate([
            esp32_wall_width,
            -DIFFERENCE_CLEARANCE,
            -DIFFERENCE_CLEARANCE
            ])
            cube([
                cavity_x,
                esp32_wall_width + DIFFERENCE_CLEARANCE * 2,
                esp32_wall_z + DIFFERENCE_CLEARANCE * 2
                ]);

        // open the back, from the board up, so the antenna cable can leave
        translate([
            ( esp32_holder_x - esp32_antenna_cutout_x ) / 2,
            esp32_holder_y - esp32_wall_width - DIFFERENCE_CLEARANCE,
            esp32_offset_z
            ])
            cube([
                esp32_antenna_cutout_x,
                esp32_wall_width + DIFFERENCE_CLEARANCE * 2,
                esp32_wall_z
                ]);

        // open both sides at the pads that get wired, from the board up so the wires can leave
        for( x = [
            -DIFFERENCE_CLEARANCE,
            esp32_holder_x - esp32_wall_width - DIFFERENCE_CLEARANCE
            ] )
            translate([
                x,
                esp32_wall_width
                    + esp32_clearance
                    + esp32_first_pin_y
                    + ( min( esp32_wired_pin_list ) - 0.5 ) * esp32_pin_pitch
                    - esp32_pin_cutout_margin,
                esp32_offset_z
                ])
                cube([
                    esp32_wall_width + DIFFERENCE_CLEARANCE * 2,
                    ( max( esp32_wired_pin_list ) - min( esp32_wired_pin_list ) + 1 )
                        * esp32_pin_pitch
                        + esp32_pin_cutout_margin * 2,
                    esp32_wall_z
                    ]);
    }

    // pad that raises the board, left out under the solder pads on the left and right
    translate([ esp32_wall_width + esp32_clearance + esp32_pads_x, esp32_wall_width, 0 ])
        cube([ esp32_x - esp32_pads_x * 2, cavity_y, esp32_offset_z ]);

    // clips over the corners at the back, just above the board, to keep it from popping out
    for( x = [ 0, esp32_holder_x - esp32_wall_width - esp32_clip_xy ] )
        translate([
            x,
            esp32_holder_y - esp32_wall_width - esp32_clip_xy,
            esp32_offset_z + esp32_board_only_z + esp32_clearance
            ])
            cube([
                esp32_wall_width + esp32_clip_xy,
                esp32_wall_width + esp32_clip_xy,
                esp32_clip_z
                ]);

    if( render_mode == "preview" )
    {
        %translate([
            esp32_wall_width + esp32_clearance,
            esp32_wall_width + esp32_clearance,
            esp32_offset_z
            ])
            cube([ esp32_x, esp32_y, esp32_z ]);
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// holds the PCBs while their wires are soldered. just the base and stand so far
module SolderingJig()
{
    RoundedCube(
        soldering_jig_base_x,
        soldering_jig_base_y,
        soldering_jig_base_z,
        soldering_jig_base_rounding_r,
        round_top = false,
        round_bottom = false
        );

    // raised version on the base, centered near the front (-y) edge
    translate([
        soldering_jig_base_x / 2,
        soldering_jig_label_offset_y + label_area_y / 2,
        soldering_jig_base_z - DIFFERENCE_CLEARANCE
        ])
        _VersionLabel( label_depth + DIFFERENCE_CLEARANCE );

    // two posts for alligator clips, just above the version label
    for( x = [
        -soldering_jib_alligator_clip_spacing_x / 2,
        soldering_jib_alligator_clip_spacing_x / 2
        ] )
        translate([
            soldering_jig_base_x / 2 + x,
            soldering_jig_label_offset_y + label_area_y + soldering_jib_alligator_clip_r,
            soldering_jig_base_z - DIFFERENCE_CLEARANCE
            ])
            cylinder(
                r = soldering_jib_alligator_clip_r,
                h = soldering_jib_alligator_clip_z + DIFFERENCE_CLEARANCE
                );

    // stand, from the center of the base, to raise the jig up
    translate([
        soldering_jig_base_x / 2,
        soldering_jig_base_y / 2,
        soldering_jig_base_z - DIFFERENCE_CLEARANCE
        ])
        cylinder( r = soldering_jig_stand_r, h = soldering_jig_stand_z + DIFFERENCE_CLEARANCE );

    // the two holders make a T across the top of the stand. each side points away from the stand
    // and is tilted up at its free end, about the center of the top of the stand. the end of each
    // holder nearest the stand is moved out by the extension
    center_x = soldering_jig_base_x / 2;
    center_y = soldering_jig_base_y / 2;
    stand_top_z = soldering_jig_base_z + soldering_jig_stand_z - DIFFERENCE_CLEARANCE;
    board_z = soldering_jig_arm_width + soldering_jig_arm_clearance;

    translate([ center_x, center_y, stand_top_z ])
        rotate([ 0, -soldering_jig_tilt, 0 ])
            _SolderingJigSide( esp32_x, soldering_jig_esp32_arm_y )
                translate([ soldering_jig_extension_x + esp32_y, -esp32_x / 2, board_z ])
                    rotate([ 0, 0, 90 ])
                        _SolderingJigESP32();

    // built the same way as the other side, then mirrored to the -x side
    translate([ center_x, center_y, stand_top_z ])
        rotate([ 0, soldering_jig_tilt, 0 ])
            mirror([ 1, 0, 0 ])
                _SolderingJigSide( weight_module_y, soldering_jig_weightmodule_arm_y )
                    translate([
                        soldering_jig_extension_x + weight_module_x,
                        -weight_module_y / 2,
                        board_z
                        ])
                        rotate([ 0, 0, 90 ])
                            _SolderingJigWeightModule();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// one side of the crossbar, built on the +x side with the bottom of its floor at z = 0 and the
// center of the stand at x = 0. the child is the holder, already placed
module _SolderingJigSide( board_across, tube_y )
{
    holder_width = board_across + soldering_jig_arm_width * 2 + soldering_jig_arm_clearance * 2;
    reach = soldering_jig_extension_x + tube_y;

    // flat extension of the holders' floor, to move the holders apart
    translate([ 0, -holder_width / 2, 0 ])
        cube([
            soldering_jig_extension_x + DIFFERENCE_CLEARANCE,
            holder_width,
            soldering_jig_arm_width
            ]);

    // gusset under the crossbar: a 45 degree wedge from the stand, so it prints without support.
    // the part inside the stand just fuses it
    translate([ 0, 0, DIFFERENCE_CLEARANCE ])
        rotate([ 90, 0, 0 ])
            linear_extrude( height = soldering_jig_gusset_width, center = true )
                polygon([ [ 0, 0 ], [ 0, -reach ], [ reach, 0 ] ]);

    // ridge behind the board, on the floor, so it can't slide off the end nearest the stand
    translate([
        soldering_jig_extension_x - soldering_jig_arm_width,
        -( board_across + soldering_jig_arm_clearance * 2 ) / 2,
        soldering_jig_arm_width - DIFFERENCE_CLEARANCE
        ])
        cube([
            soldering_jig_arm_width,
            board_across + soldering_jig_arm_clearance * 2,
            soldering_jig_arm_clearance + soldering_jig_stop_z + DIFFERENCE_CLEARANCE
            ]);

    children();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module _SolderingJigESP32()
{
    %cube([ esp32_x, esp32_y, esp32_z ]);

    difference()
    {
        translate([
            -soldering_jig_arm_width - soldering_jig_arm_clearance,
            esp32_y - soldering_jig_esp32_arm_y,
            -soldering_jig_arm_width - soldering_jig_arm_clearance
            ])
            cube([
                esp32_x + soldering_jig_arm_width * 2 + soldering_jig_arm_clearance * 2,
                soldering_jig_esp32_arm_y,
                esp32_pcb_z + soldering_jig_arm_width * 2 + soldering_jig_arm_clearance * 2 ]);

        // cut out the center
        translate([
            -soldering_jig_arm_clearance - DIFFERENCE_CLEARANCE,
            esp32_y - soldering_jig_esp32_arm_y - DIFFERENCE_CLEARANCE,
            -soldering_jig_arm_clearance - DIFFERENCE_CLEARANCE
            ])
            cube([
                esp32_x + soldering_jig_arm_clearance * 2 + DIFFERENCE_CLEARANCE * 2,
                soldering_jig_esp32_arm_y + DIFFERENCE_CLEARANCE * 2,
                esp32_pcb_z + soldering_jig_arm_clearance * 2 + DIFFERENCE_CLEARANCE * 2
                ]);

        // cut out the top
        translate([
            soldering_jig_esp32_arm_x,
            esp32_y - soldering_jig_esp32_arm_y - DIFFERENCE_CLEARANCE,
            esp32_pcb_z + soldering_jig_arm_clearance
            ])
            cube([
                esp32_x - soldering_jig_esp32_arm_x * 2,
                soldering_jig_esp32_arm_y + DIFFERENCE_CLEARANCE * 2,
                soldering_jig_arm_width + DIFFERENCE_CLEARANCE * 2
                ]);
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the board is held by its long edges, at one narrow end, so the pads on the narrow ends stay open.
// across the holder the board is weight_module_y, and its length is weight_module_x
module _SolderingJigWeightModule()
{
    %cube([ weight_module_y, weight_module_x, weight_module_z ]);

    difference()
    {
        translate([
            -soldering_jig_arm_width - soldering_jig_arm_clearance,
            weight_module_x - soldering_jig_weightmodule_arm_y,
            -soldering_jig_arm_width - soldering_jig_arm_clearance
            ])
            cube([
                weight_module_y + soldering_jig_arm_width * 2 + soldering_jig_arm_clearance * 2,
                soldering_jig_weightmodule_arm_y,
                weight_module_pcb_z + soldering_jig_arm_width * 2 + soldering_jig_arm_clearance * 2
                ]);

        // cut out the center
        translate([
            -soldering_jig_arm_clearance - DIFFERENCE_CLEARANCE,
            weight_module_x - soldering_jig_weightmodule_arm_y - DIFFERENCE_CLEARANCE,
            -soldering_jig_arm_clearance - DIFFERENCE_CLEARANCE
            ])
            cube([
                weight_module_y + soldering_jig_arm_clearance * 2 + DIFFERENCE_CLEARANCE * 2,
                soldering_jig_weightmodule_arm_y + DIFFERENCE_CLEARANCE * 2,
                weight_module_pcb_z + soldering_jig_arm_clearance * 2 + DIFFERENCE_CLEARANCE * 2
                ]);

        // cut out the top
        translate([
            soldering_jig_weightmodule_arm_x,
            weight_module_x - soldering_jig_weightmodule_arm_y - DIFFERENCE_CLEARANCE,
            weight_module_pcb_z + soldering_jig_arm_clearance
            ])
            cube([
                weight_module_y - soldering_jig_weightmodule_arm_x * 2,
                soldering_jig_weightmodule_arm_y + DIFFERENCE_CLEARANCE * 2,
                soldering_jig_arm_width + DIFFERENCE_CLEARANCE * 2
                ]);
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
