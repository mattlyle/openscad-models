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
// render_mode = "print-lock-test-shell";
// render_mode = "print-lithophane-test";

// preview only: the gap left between the base and the core dropped out of it, and how far apart
// the side by side views are
preview_core_drop = 10.0;
preview_spacing = 160.0;

// the build script passes in the real version when it renders, so leave this as a placeholder
BUILD_SCRIPT_VERSION = "vXX";

// the version is engraved inside both parts: on the inner part's floor beside the rocker's
// sleeve, and on the outer part's inside wall, halfway between the two sets of text
version_font_size = 5.0;
version_depth = 0.4;

// wide enough for the strip ring round the battery holder to leave the strip's light room to
// spread before it reaches the letters
base_r = 122.0 / 2;

// tall enough inside for the battery holder to sit up on pegs above the rocker switch
base_z = 52.0;

// 45 degree chamfer on the top outside edge
base_top_bevel = 5.0;

base_color = "dimgray";

// a light, translucent filament so the leds behind it glow through
text_color = "white";

// full thickness of the side wall and the top, like the thick (dark) part of a lithophane
base_wall = 3.0;

// the letters go all the way through the base; the text part only fills this much of each hole,
// flush with the outside, so it's thin enough for the leds to shine through; thick enough for two
// full walls, so the slicer can print the letters' edges cleanly against the base's
text_skin = 1.2;

text_font = "Liberation Sans:style=Bold";

text_top_line = "ORDER OF";
text_top_font_size = 8.5;

// the top line is small, so its strokes are too thin to print well; each letter is grown this much
// all round, and spaced out by the same, to make it heavier
text_top_bold = 0.15;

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

// the spin lock that holds the core in: a tooth sticks out from a post on the core's rim in each
// gap between the two runs of text; it slides up a slot in the base's inside wall, then the core
// turns this far (counterclockwise from above, clockwise looking at the bottom) to carry the tooth
// along a groove, where friction holds it
lock_travel_angle = 10.0;
lock_tooth_w = 6.0;
lock_tooth_h = 3.0;
lock_tooth_bottom_z = 4.0;
lock_post_t = 1.6;

// how deep the slot and groove go into the wall, and the play around the tooth in them, out, up
// and down; and along the wall, each side of the tooth in the slot
lock_groove_depth = 1.5;
lock_clearance = 0.3;
lock_slot_clearance = 0.4;

// the test piece: just the bottom of the base, this tall, to try the lock with the real core
lock_test_h = 12.0;

// the 4xAA holder, with room at the back (+y) end for its leads to bend; it is not printed, it sits
// up on pegs above the rocker switch and the protoboard
battery_holder_x = 61.5;
battery_holder_y = 59.0;
battery_holder_z = 17.0;
battery_lead_room_y = 4.0;

// the holder sits this far toward the front (-y) of center, to leave a wide gap at the back for
// the dimmer and the switch; the ring grows to clear its corners
battery_holder_front_shift = 6.0;
battery_color = "black";
battery_lead_room_color = "red";

// in the preview the leads' room spans this much of the holder's width, centered
battery_lead_room_x_fraction = 2 / 3;

// a peg under each corner of the holder, and a guide along each long side to stop it turning or
// sliding sideways; the guides reach this far up the holder's sides
battery_peg_d = 6.0;
battery_peg_inset = 4.0;
battery_guide_t = 2.5;
battery_guide_length = 20.0;
battery_guide_clearance = 0.4;
battery_guide_rise = 8.0;

// above the rocker's prongs, for the wires soldered on and bent over
battery_wire_room_z = 3.0;

// the rocker (at the front) and the dimmer's shaft (at the back) sit this far either side of the
// center, on the front-to-back center line, so they match from underneath
controls_y = 34.0;

// the KCD1 rocker switch, pushed up from below until its bezel stops against a ledge, with a sleeve
// above that hugs its body; its long side runs side to side, and only its ends have teeth, which
// snap into grooves in the sleeve's end walls; rocker_body_x is the listing's 19 mm hole, a guess
// until measured, and so is the teeth's depth
rocker_bezel_x = 21.45;
rocker_bezel_y = 14.8;
rocker_below_ledge_z = 6.0;
rocker_body_x = 19.0;
rocker_body_y = 12.1;
rocker_body_z = 10.8;
rocker_prong_z = 7.6;
rocker_tooth_z = 3.44;
rocker_tooth_depth = 1.0;
rocker_color = "teal";

// the rocker sits this far up off the table, so it can't be pressed by it
rocker_table_clearance = 0.5;
rocker_recess_clearance = 0.5;
rocker_sleeve_clearance = 0.5;
rocker_sleeve_h = 6.0;
rocker_sleeve_wall = 2.0;
rocker_groove_h = 2.0;

// the pwm dimmer board stands on end at the back, its knob's bare shaft pointing straight down
// through a plate and held there by the pot's nut, with a pocket underneath to get fingers round
// the shaft; sizes are measured with the board lying flat, parts up, shaft pointing along x:
// the board with its overhanging parts, how far the shaft and threads reach past the board's end,
// and the shaft's center from the board's long edge; the shaft's height above the board's
// underside and the threads' diameter are guesses until measured
dimmer_board_x = 32.3;
dimmer_board_y = 24.3;
dimmer_board_z = 16.6;
dimmer_shaft_length = 14.8;
dimmer_shaft_offset_y = 7.5;
dimmer_shaft_z = 6.5;
dimmer_shaft_d = 6.0;
dimmer_bushing_d = 7.0;
dimmer_color = "purple";

dimmer_plate_h = 2.0;
dimmer_bushing_clearance = 0.4;
dimmer_shaft_table_clearance = 0.5;
dimmer_pocket_d = 28.0;
dimmer_pocket_wall = 2.0;

// a guide up each side of the board, hugging its widest parts, so it can't spin on the nut
dimmer_guide_t = 2.0;
dimmer_guide_clearance = 0.3;
dimmer_guide_h = 14.0;

// the guides only brace the circuit board's sides, at the front of the dimmer, so they are short
// and start this far in front of the board's underside, toward the center
dimmer_guide_front_reach = 6.0;

// a small square tab, the guide's full height, on each guide's back end hooks over the parts side
// of the circuit board, so the board can't tip back off the guides even without the pot's nut;
// the guides run back just far enough to carry them; the board's thickness is a guess until
// measured
dimmer_pcb_t = 1.6;
dimmer_tab_w = 2.0;

// a thin wall across the guides' front ends, between the dimmer and the battery holder, so the parts
// on the back of the board can't touch the holder's metal; it reaches this far above the holder
dimmer_wall_t = 1.5;
dimmer_wall_above_holder = 1.0;

// at least this much between the dimmer and the holder, and between the parts and the ceiling
parts_gap_min = 1.0;

// the protoboard for the resistors and wire splices sits under the battery holder, its long side
// running side to side, squeezed between the holder's back pegs and the rocker's sleeve; it rests
// on a short standoff at each corner with a pin up through its mounting hole; the standoffs lift it
// so the solder joints underneath clear the floor; the holes' centers sit this far in from the
// board's edges, and the pins' tips are chamfered to find them; the slot is tight, so the board
// only keeps this small gap from the pegs and the sleeve
protoboard_x = 50.8;
protoboard_y = 38.2;
protoboard_t = 1.5;
protoboard_hole_d = 2.0;
protoboard_hole_inset = 3.25;
protoboard_gap = 0.2;
protoboard_standoff_d = 5.5;
protoboard_standoff_h = 4.0;
protoboard_pin_clearance = 0.3;
protoboard_pin_above = 3.0;
protoboard_pin_chamfer = 0.5;
protoboard_color = "green";

// the led strip sticks round the outside of this ring, facing out through the letters; it clears
// the holder's corners, and runs up from the floor to the top of the text
strip_ring_wall = 1.6;
strip_ring_clearance = 0.5;

// a half round notch down from the top of the ring, for the two strips' leads to pass inside; it
// sits in the gap between the two runs of text, where the strips' ends are hidden
strip_lead_notch_r = 3.0;

// the strip, measured; two rows of it go round the ring
strip_w = 8.1;
strip_t = 2.0;
strip_color = "white";

// small ledges on the ring just above and below each row, to line the strip up against; the gap
// between a row's two ledges is the strip's width plus a little play; the 1 mm overhang under the
// upper ledges prints fine without support
strip_ledge_depth = 1.0;
strip_ledge_h = 0.8;
strip_ledge_play = 0.4;

// at least this much between the face of the strip and the inside of the base's wall
strip_light_gap_min = 5.0;

// each row's middle sits this far up the text, from the bottom of the bottom line to the top of the
// top line, so the light from both rows overlaps on both lines
strip_row_height_fraction_list = [ 0.25, 0.70 ];

// tabs stick out from the strip ring above the top row, to just short of the base's wall, so the
// core stays square as it slides in; each side has one above each of these letters of the bottom
// line (the L and the E), where the top line doesn't reach, so they shade no letters; their
// undersides slope up at 45 degrees so they print without support, and their top outside edges are
// chamfered so they slide past the edges of the letter holes
core_guide_letter_index_list = [ 1, 6 ];
core_guide_w = 8.0;
core_guide_clearance = 0.5;
core_guide_face_h = 1.0;
core_guide_chamfer = 1.0;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 64 : 256;

text_top_metrics = textmetrics( text = text_top_line, size = text_top_font_size, font = text_font );

// textmetrics scales with the font size, so size 1 metrics give the size that fits each limit
text_bottom_size_1_metrics = textmetrics( text = text_bottom_line, size = 1, font = text_font );

// the top line's height, grown by its bold all round
text_top_z = text_top_metrics.size.y + text_top_bold * 2;

// the space left for the bottom line, with the top line right under the bevel
text_bottom_space_z = base_z
    - base_top_bevel
    - text_margin_z
    - text_top_z
    - text_line_gap
    - text_margin_z;

text_bottom_font_size = min(
    text_bottom_space_z / text_bottom_size_1_metrics.size.y,
    base_r * text_bottom_max_angle * PI / 180 / SumList( _TextAdvanceList( text_bottom_line, 1 ) )
    );
text_bottom_z = text_bottom_size_1_metrics.size.y * text_bottom_font_size;

// when the width limit is the one that set the bottom line's size, there's height to spare; the two
// lines stay text_line_gap apart, and the spare height is split above and below them
text_spare_z = text_bottom_space_z - text_bottom_z;

text_bottom_baseline_z = text_margin_z
    + text_spare_z / 2
    - text_bottom_size_1_metrics.position.y * text_bottom_font_size;

text_top_top_z = base_z - base_top_bevel - text_margin_z - text_spare_z / 2;
text_top_baseline_z = text_top_top_z
    - text_top_bold
    - text_top_metrics.size.y
    - text_top_metrics.position.y;

text_cut_inner_r = base_r - base_wall - text_cut_overrun;

base_inner_r = base_r - base_wall;
core_r = base_inner_r - core_clearance;

// the holder's front corners, shifted forward, are the farthest out
battery_holder_long_y = battery_holder_y + battery_lead_room_y;
strip_ring_inner_r = norm([
    battery_holder_x / 2,
    battery_holder_long_y / 2 + battery_holder_front_shift
    ])
    + strip_ring_clearance;
strip_ring_outer_r = strip_ring_inner_r + strip_ring_wall;
strip_ring_top_z = text_top_top_z;

base_ceiling_z = base_z - base_wall;

version_wall_angle = ( text_side_angle_list[ 0 ] + text_side_angle_list[ 1 ] ) / 2;
version_wall_z = ( core_floor_h + base_ceiling_z ) / 2;

// along the inside of the wall, mm to degrees
lock_mm_to_angle = 180 / ( PI * base_inner_r );

lock_tooth_angle = lock_tooth_w * lock_mm_to_angle;
lock_slot_angle = ( lock_tooth_w + lock_slot_clearance * 2 ) * lock_mm_to_angle;
lock_groove_angle = lock_slot_angle + lock_travel_angle;

lock_groove_outer_r = base_inner_r + lock_groove_depth;
lock_tooth_outer_r = lock_groove_outer_r - lock_clearance;
lock_tooth_top_z = lock_tooth_bottom_z + lock_tooth_h;
lock_groove_bottom_z = lock_tooth_bottom_z - lock_clearance;
lock_groove_top_z = lock_tooth_top_z + lock_clearance;

// each lock's groove is centered in a gap between the runs of text; the slot is at the start of
// the groove, and the tooth ends up the travel along from it
lock_angle_list = [
    for( i = [ 0 : len( text_side_angle_list ) - 1 ] )
        let( next_i = ( i + 1 ) % len( text_side_angle_list ) )
            (
                text_side_angle_list[ i ]
                + text_side_angle_list[ next_i ]
                + ( next_i == 0 ? 360 : 0 )
            ) / 2
    ];
lock_slot_offset_angle = ( lock_slot_angle - lock_groove_angle ) / 2;
lock_tooth_offset_angle = lock_slot_offset_angle + lock_travel_angle;

assert(
    lock_tooth_w + lock_slot_clearance * 2 <= lock_travel_angle / lock_mm_to_angle,
    "the lock's travel is too short to carry the tooth clear of its slot"
    );
assert(
    lock_groove_angle <= 360 / len( text_side_angle_list ) - text_bottom_max_angle,
    "the lock's groove runs into the text"
    );
assert(
    lock_groove_bottom_z > 0 && lock_tooth_bottom_z >= core_floor_h,
    "the lock's tooth has to sit above the core's floor, with wall left under its groove"
    );
assert(
    core_r - lock_post_t >= strip_ring_outer_r + strip_t,
    "the lock's post runs into the strip"
    );

strip_lead_notch_angle = ( text_side_angle_list[ 0 ] + text_side_angle_list[ 1 ] ) / 2;

// the rocker's stack, from the table up
rocker_ledge_z = rocker_table_clearance + rocker_below_ledge_z;
rocker_sleeve_top_z = rocker_ledge_z + rocker_sleeve_h;
rocker_recess_x = rocker_bezel_x + rocker_recess_clearance * 2;
rocker_recess_y = rocker_bezel_y + rocker_recess_clearance * 2;
rocker_sleeve_x = rocker_body_x + rocker_sleeve_clearance * 2;
rocker_sleeve_y = rocker_body_y + rocker_sleeve_clearance * 2;
rocker_boss_x = rocker_recess_x + rocker_sleeve_wall * 2;
rocker_boss_y = rocker_recess_y + rocker_sleeve_wall * 2;
rocker_prongs_top_z = rocker_ledge_z + rocker_body_z + rocker_prong_z;

// the holder sits just above the rocker's prongs and their wires
battery_holder_bottom_z = rocker_prongs_top_z + battery_wire_room_z;
battery_holder_top_z = battery_holder_bottom_z + battery_holder_z;
battery_holder_front_y = -battery_holder_long_y / 2 - battery_holder_front_shift;
battery_holder_back_y = battery_holder_front_y + battery_holder_long_y;
battery_peg_x = battery_holder_x / 2 - battery_peg_inset;
battery_peg_y_list = [
    battery_holder_front_y + battery_peg_inset,
    battery_holder_front_y + battery_holder_y - battery_peg_inset
    ];
battery_guide_x = battery_holder_x / 2 + battery_guide_clearance + battery_guide_t / 2;
battery_holder_mid_y = battery_holder_front_y + battery_holder_long_y / 2;

// the dimmer stands with its shaft's tip just off the table, the pot's face on the plate, and its
// board's underside toward the front
dimmer_plate_top_z = dimmer_shaft_table_clearance + dimmer_shaft_length;
dimmer_plate_bottom_z = dimmer_plate_top_z - dimmer_plate_h;
dimmer_top_z = dimmer_plate_top_z + dimmer_board_x;
dimmer_front_y = controls_y - dimmer_shaft_z;
dimmer_back_y = dimmer_front_y + dimmer_board_z;
dimmer_side_x_list = [ -dimmer_shaft_offset_y, dimmer_board_y - dimmer_shaft_offset_y ];
dimmer_boss_r = dimmer_pocket_d / 2 + dimmer_pocket_wall;
dimmer_guide_front_y = dimmer_front_y - dimmer_guide_front_reach;
dimmer_tab_front_y = dimmer_front_y + dimmer_pcb_t + dimmer_guide_clearance;
dimmer_guide_back_y = dimmer_tab_front_y + dimmer_tab_w;
dimmer_guide_top_z = dimmer_plate_top_z + dimmer_guide_h;
dimmer_wall_top_z = battery_holder_top_z + dimmer_wall_above_holder;
dimmer_guide_x_list = [
    dimmer_side_x_list[ 0 ] - dimmer_guide_clearance - dimmer_guide_t / 2,
    dimmer_side_x_list[ 1 ] + dimmer_guide_clearance + dimmer_guide_t / 2
    ];

// the board's back corners tuck in front of the round back pegs, or the dimmer's pocket if the
// board is narrow enough to pass between the pegs; its front edge stops at the rocker's sleeve,
// and it's centered in the slot between
protoboard_peg_dx = battery_peg_x - protoboard_x / 2;
protoboard_peg_reach = battery_peg_d / 2 + protoboard_gap;
protoboard_dimmer_limit_y = controls_y - dimmer_boss_r - protoboard_gap;
protoboard_back_limit_y = protoboard_peg_dx >= protoboard_peg_reach
    ? protoboard_dimmer_limit_y
    : min(
        protoboard_dimmer_limit_y,
        battery_peg_y_list[ 1 ]
            - sqrt( protoboard_peg_reach ^ 2 - max( protoboard_peg_dx, 0 ) ^ 2 )
        );
rocker_boss_back_y = -controls_y + rocker_boss_y / 2;
protoboard_front_limit_y = rocker_boss_back_y + protoboard_gap;
protoboard_center_y = ( protoboard_back_limit_y + protoboard_front_limit_y ) / 2;
protoboard_hole_x = protoboard_x / 2 - protoboard_hole_inset;
protoboard_hole_y = protoboard_y / 2 - protoboard_hole_inset;
protoboard_bottom_z = core_floor_h + protoboard_standoff_h;

// the board covers the floor in front of the dimmer, so the version goes on the floor beside the
// rocker's sleeve, halfway out to the front pegs, reading front to back
version_floor_x = ( rocker_boss_x / 2 + battery_peg_x - battery_peg_d / 2 ) / 2;

assert(
    battery_holder_top_z + parts_gap_min <= base_ceiling_z,
    str( "the battery holder's top, at ", battery_holder_top_z, ", is too close to the ceiling" )
    );
assert(
    dimmer_top_z + parts_gap_min <= base_ceiling_z,
    str( "the dimmer's top, at ", dimmer_top_z, ", is too close to the ceiling" )
    );
assert(
    dimmer_wall_top_z + parts_gap_min <= base_ceiling_z,
    "the wall between the dimmer and the holder is too close to the ceiling"
    );
assert(
    dimmer_guide_front_y >= battery_holder_back_y - battery_lead_room_y,
    "the wall between the dimmer and the holder runs into the holder"
    );
assert(
    dimmer_front_y - battery_holder_back_y >= parts_gap_min,
    "the dimmer runs into the back of the battery holder"
    );
assert(
    max([ for( x = dimmer_side_x_list ) norm([ x, dimmer_back_y ]) ]) + parts_gap_min
        <= strip_ring_inner_r,
    "the dimmer runs into the strip ring"
    );
assert(
    norm([ rocker_boss_x / 2, -controls_y - rocker_boss_y / 2 ]) <= strip_ring_inner_r,
    "the rocker's sleeve runs into the strip ring"
    );
assert(
    max([ for( x = dimmer_guide_x_list ) norm([ abs( x ) + dimmer_guide_t / 2, dimmer_guide_back_y ]) ])
        <= strip_ring_inner_r,
    "the dimmer's guides run into the strip ring"
    );
assert(
    controls_y + dimmer_boss_r <= strip_ring_outer_r,
    "the dimmer's pocket pokes out past the strip ring"
    );
assert(
    protoboard_back_limit_y - protoboard_front_limit_y >= protoboard_y,
    str(
        "the protoboard doesn't fit between the back pegs and the rocker's sleeve, it needs ",
        protoboard_y, " and has ", protoboard_back_limit_y - protoboard_front_limit_y
        )
    );
assert(
    version_floor_x - version_font_size / 2 >= rocker_boss_x / 2 + parts_gap_min,
    "there's no room for the version beside the rocker's sleeve"
    );
assert(
    protoboard_bottom_z + protoboard_t + parts_gap_min <= battery_holder_bottom_z,
    "the protoboard is too close to the battery holder"
    );
strip_light_gap = base_inner_r - ( strip_ring_outer_r + strip_t );

// each row's slot between its ledges, ledges included
strip_row_slot_h = strip_w + strip_ledge_play;
strip_row_ledged_h = strip_row_slot_h + strip_ledge_h * 2;

text_block_bottom_z = text_margin_z + text_spare_z / 2;
strip_row_bottom_z_list = [
    for( fraction = strip_row_height_fraction_list )
        text_block_bottom_z + ( text_top_top_z - text_block_bottom_z ) * fraction - strip_w / 2
    ];

assert(
    strip_row_bottom_z_list[ 1 ] - strip_row_bottom_z_list[ 0 ] >= strip_row_ledged_h,
    "the two strip rows' ledges overlap"
    );
assert(
    strip_row_bottom_z_list[ 0 ] - strip_ledge_play / 2 - strip_ledge_h >= core_floor_h,
    "the bottom strip row's lower ledge runs into the floor"
    );

// the guides start on top of the top row's upper ledge
core_guide_bottom_z = strip_row_bottom_z_list[ 1 ] + strip_w + strip_ledge_play / 2 + strip_ledge_h;
core_guide_tip_r = base_inner_r - core_guide_clearance;
core_guide_tip_bottom_z = core_guide_bottom_z + core_guide_tip_r - strip_ring_outer_r;
core_guide_top_z = core_guide_tip_bottom_z + core_guide_face_h + core_guide_chamfer;
core_guide_angle = core_guide_w / core_guide_tip_r * 180 / PI;

// the inside of the wall is straight up to where the 45 degree bevel's inside starts
base_inner_wall_top_z = base_z - base_top_bevel - base_wall * ( sqrt( 2 ) - 1 );

text_bottom_advance_list = _TextAdvanceList( text_bottom_line, text_bottom_font_size );
core_guide_angle_list = [
    for( side_angle = text_side_angle_list, i = core_guide_letter_index_list )
        side_angle
            + (
                SumTo( text_bottom_advance_list, i )
                + text_bottom_advance_list[ i ] / 2
                - SumList( text_bottom_advance_list ) / 2
            ) / base_r * 180 / PI
    ];

// half the top line's spread round the base, bold and all
text_top_half_angle = SumList([
    for( advance = _TextAdvanceList( text_top_line, text_top_font_size ) )
        advance + text_top_bold * 2
    ]) / 2 / base_r * 180 / PI;

assert(
    core_guide_top_z <= base_inner_wall_top_z,
    "the core's guides reach up into the bevel, where the wall leans in"
    );
assert(
    min([
        for( side_angle = text_side_angle_list, angle = core_guide_angle_list )
            let( offset = abs( ( angle - side_angle + 540 ) % 360 - 180 ) )
                offset < 90 ? offset : 360
        ]) - core_guide_angle / 2 >= text_top_half_angle,
    "a core guide is under the top line, where it would shade the letters"
    );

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
    // the core alone; the spin lock's test piece
    _OuterPart();
    translate([ 0, 0, -core_floor_h - preview_core_drop ])
        _CoreWithParts();

    translate([ preview_spacing, 0, 0 ])
        _OuterPart();

    translate([ preview_spacing * 2, 0, 0 ])
        _CoreWithParts();

    translate([ preview_spacing * 3, 0, 0 ])
        color( base_color )
            LockTestShell();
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
else if( render_mode == "print-lithophane-test" )
{
    // the outer part without the horse, to try the letters' glow; print it together with
    // print-horse-text, which lines up with it
    Base();
}
else if( render_mode == "print-lock-test-shell" )
{
    // the spin lock's test piece: the bottom of the outer part, to try with the real core
    LockTestShell();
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

    // the protoboard on its standoffs, drawn before the see-through parts so
    // they don't hide it in the preview
    translate([ 0, protoboard_center_y, protoboard_bottom_z ])
        color( protoboard_color )
            _CenteredCube([ protoboard_x, protoboard_y, protoboard_t ]);

    // the holder and its leads' room together are centered across, shifted forward, up on the pegs
    translate([ -battery_holder_x / 2, battery_holder_front_y, battery_holder_bottom_z ])
    {
        // see-through, so the protoboard and wiring underneath show
        color( battery_color, 0.4 )
            cube([ battery_holder_x, battery_holder_y, battery_holder_z ]);

        // the leads leave from the holder's front end; drawn there they poke past the strip ring, but
        // in real life they exit about a third of the way in, where the ring has room for them
        translate([
            battery_holder_x * ( 1 - battery_lead_room_x_fraction ) / 2,
            -battery_lead_room_y,
            0
            ])
            color( battery_lead_room_color, 0.4 )
                cube([
                    battery_holder_x * battery_lead_room_x_fraction,
                    battery_lead_room_y,
                    battery_holder_z
                    ]);
    }

    // the rocker: bezel and rocker below the ledge, body and prongs above
    color( rocker_color )
        translate([ 0, -controls_y, 0 ])
        {
            translate([ 0, 0, rocker_table_clearance ])
                _CenteredCube([ rocker_bezel_x, rocker_bezel_y, rocker_below_ledge_z ]);

            translate([ 0, 0, rocker_ledge_z ])
                _CenteredCube([ rocker_body_x, rocker_body_y, rocker_body_z + rocker_prong_z ]);
        }

    // the dimmer standing on end, with its shaft down into the pocket
    color( dimmer_color )
    {
        translate([ dimmer_side_x_list[ 0 ], dimmer_front_y, dimmer_plate_top_z ])
            cube([ dimmer_board_y, dimmer_board_z, dimmer_board_x ]);

        translate([ 0, controls_y, dimmer_shaft_table_clearance ])
            cylinder( d = dimmer_shaft_d, h = dimmer_shaft_length );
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

        _VersionWallCut();

        _LockCuts();
    }
}

// just the bottom of the base's wall, with the locks' slots and grooves
module LockTestShell()
{
    intersection()
    {
        difference()
        {
            _BaseBody();

            _LockCuts();
        }

        cylinder( r = base_r + DIFFERENCE_CLEARANCE, h = lock_test_h );
    }
}

// each lock's slot up from the bottom, and its groove along the wall
module _LockCuts()
{
    for( lock_angle = lock_angle_list )
    {
        _ArcSweep( lock_angle + lock_slot_offset_angle, lock_slot_angle )
            translate([ base_inner_r - DIFFERENCE_CLEARANCE, -DIFFERENCE_CLEARANCE ])
                square([
                    lock_groove_depth + DIFFERENCE_CLEARANCE,
                    lock_groove_top_z + DIFFERENCE_CLEARANCE
                    ]);

        _ArcSweep( lock_angle, lock_groove_angle )
            translate([ base_inner_r - DIFFERENCE_CLEARANCE, lock_groove_bottom_z ])
                square([
                    lock_groove_depth + DIFFERENCE_CLEARANCE,
                    lock_groove_top_z - lock_groove_bottom_z
                    ]);
    }
}

// the given profile (x is the radius) swept round the given angle, centered on center_angle,
// where 0 is the front (-y) like the text's angles
module _ArcSweep( center_angle, angle )
{
    rotate([ 0, 0, center_angle - angle / 2 - 90 ])
        rotate_extrude( angle = angle )
            children();
}

// flat text pushed straight out through the wall, kept to a skin the engraving's depth into the
// wall's inside, so it follows the curve; mirrored to read from inside
module _VersionWallCut()
{
    rotate([ 0, 0, version_wall_angle ])
        intersection()
        {
            translate([ 0, 0, version_wall_z ])
                rotate([ 90, 0, 0 ])
                    mirror([ 1, 0, 0 ])
                        linear_extrude( base_r )
                            _VersionText();

            difference()
            {
                cylinder( r = base_inner_r + version_depth, h = base_z );

                translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                    cylinder(
                        r = base_inner_r - DIFFERENCE_CLEARANCE,
                        h = base_z + DIFFERENCE_CLEARANCE * 2
                        );
            }
        }
}

module _VersionText()
{
    text(
        BUILD_SCRIPT_VERSION,
        size = version_font_size,
        font = text_font,
        halign = "center",
        valign = "center"
        );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// shown in place; it prints as it sits, floor down
module Core()
{
    ring_h = strip_ring_top_z - core_floor_h + DIFFERENCE_CLEARANCE;

    difference()
    {
        union()
        {
            cylinder( r = core_r, h = core_floor_h );

            translate([ 0, 0, core_floor_h - DIFFERENCE_CLEARANCE ])
                difference()
                {
                    cylinder( r = strip_ring_outer_r, h = ring_h );

                    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                        cylinder( r = strip_ring_inner_r, h = ring_h + DIFFERENCE_CLEARANCE * 2 );
                }

            for( row_bottom_z = strip_row_bottom_z_list )
                translate([ 0, 0, row_bottom_z - strip_ledge_play / 2 - strip_ledge_h ])
                    _StripLedges();

            _BatteryPegsAndGuides();

            translate([ 0, -controls_y, 0 ])
                _CenteredCube([ rocker_boss_x, rocker_boss_y, rocker_sleeve_top_z ]);

            translate([ 0, controls_y, 0 ])
                cylinder( r = dimmer_boss_r, h = dimmer_plate_top_z );

            _DimmerGuides();

            _LockLugs();

            _CoreGuides();

            _ProtoboardStandoffs();
        }

        translate([ 0, -controls_y, 0 ])
            _RockerCut();

        translate([ 0, controls_y, 0 ])
            _DimmerCut();

        _StripLeadNotch();

        // the version, beside the rocker's sleeve, reading from above front to back
        translate([ version_floor_x, -controls_y, core_floor_h - version_depth ])
            rotate([ 0, 0, 90 ])
                linear_extrude( version_depth + DIFFERENCE_CLEARANCE )
                    _VersionText();
    }
}

// a peg under each corner of the holder, and a guide along each long side, up from the floor
module _BatteryPegsAndGuides()
{
    peg_h = battery_holder_bottom_z - core_floor_h + DIFFERENCE_CLEARANCE;
    guide_h = peg_h + battery_guide_rise;

    for( x = [ -battery_peg_x, battery_peg_x ], y = battery_peg_y_list )
        translate([ x, y, core_floor_h - DIFFERENCE_CLEARANCE ])
            cylinder( d = battery_peg_d, h = peg_h );

    for( x = [ -battery_guide_x, battery_guide_x ] )
        translate([ x, battery_holder_mid_y, core_floor_h - DIFFERENCE_CLEARANCE ])
            _CenteredCube([ battery_guide_t, battery_guide_length, guide_h ]);
}

// the rocker's recess, the sleeve above it, and the grooves for its teeth in the sleeve's end walls
module _RockerCut()
{
    groove_x = rocker_sleeve_x + rocker_tooth_depth * 2;

    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
        _CenteredCube([ rocker_recess_x, rocker_recess_y, rocker_ledge_z + DIFFERENCE_CLEARANCE ]);

    translate([ 0, 0, rocker_ledge_z - DIFFERENCE_CLEARANCE ])
        _CenteredCube([
            rocker_sleeve_x,
            rocker_sleeve_y,
            rocker_sleeve_h + DIFFERENCE_CLEARANCE * 2
            ]);

    translate([ 0, 0, rocker_ledge_z + rocker_tooth_z ])
        _CenteredCube([ groove_x, rocker_sleeve_y, rocker_groove_h ]);
}

// the guides up from the floor beside the board, and the wall across their front ends; the finger
// pocket is cut out from under them afterwards, so over the pocket they hang from the plate
module _DimmerGuides()
{
    guide_h = dimmer_guide_top_z - core_floor_h + DIFFERENCE_CLEARANCE;

    for( x = dimmer_guide_x_list )
        translate([
            x,
            ( dimmer_guide_front_y + dimmer_guide_back_y ) / 2,
            core_floor_h - DIFFERENCE_CLEARANCE
            ])
            _CenteredCube([ dimmer_guide_t, dimmer_guide_back_y - dimmer_guide_front_y, guide_h ]);

    // each tab points in toward the board from its guide's inner face
    for( side = [ 0, 1 ] )
    {
        inward = side == 0 ? 1 : -1;
        face_x = dimmer_guide_x_list[ side ] + inward * dimmer_guide_t / 2;

        translate([ face_x, dimmer_tab_front_y, core_floor_h - DIFFERENCE_CLEARANCE ])
            mirror([ side, 0, 0 ])
                translate([ -DIFFERENCE_CLEARANCE, 0, 0 ])
                    cube([ dimmer_tab_w + DIFFERENCE_CLEARANCE, dimmer_tab_w, guide_h ]);
    }

    // the wall runs from the outside of one guide to the outside of the other
    translate([
        dimmer_guide_x_list[ 0 ] - dimmer_guide_t / 2,
        dimmer_guide_front_y,
        core_floor_h - DIFFERENCE_CLEARANCE
        ])
        cube([
            dimmer_guide_x_list[ 1 ] - dimmer_guide_x_list[ 0 ] + dimmer_guide_t,
            dimmer_wall_t,
            dimmer_wall_top_z - core_floor_h + DIFFERENCE_CLEARANCE
            ]);
}

// a standoff under each corner of the protoboard, with a pin up through its hole
module _ProtoboardStandoffs()
{
    pin_d = protoboard_hole_d - protoboard_pin_clearance;
    pin_h = protoboard_t + protoboard_pin_above;

    for( x = [ -protoboard_hole_x, protoboard_hole_x ],
        y = [ -protoboard_hole_y, protoboard_hole_y ] )
        translate([ x, protoboard_center_y + y, core_floor_h - DIFFERENCE_CLEARANCE ])
        {
            cylinder(
                d = protoboard_standoff_d,
                h = protoboard_standoff_h + DIFFERENCE_CLEARANCE
                );

            translate([ 0, 0, protoboard_standoff_h ])
            {
                cylinder( d = pin_d, h = pin_h - protoboard_pin_chamfer );

                translate([ 0, 0, pin_h - protoboard_pin_chamfer - DIFFERENCE_CLEARANCE ])
                    cylinder(
                        d1 = pin_d,
                        d2 = pin_d - protoboard_pin_chamfer * 2,
                        h = protoboard_pin_chamfer + DIFFERENCE_CLEARANCE
                        );
            }
        }
}

// the finger pocket under the plate, and the hole through the plate for the pot's threads
module _DimmerCut()
{
    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
        cylinder( d = dimmer_pocket_d, h = dimmer_plate_bottom_z + DIFFERENCE_CLEARANCE );

    translate([ 0, 0, dimmer_plate_bottom_z - DIFFERENCE_CLEARANCE ])
        cylinder(
            d = dimmer_bushing_d + dimmer_bushing_clearance,
            h = dimmer_plate_h + DIFFERENCE_CLEARANCE * 2
            );
}

// a cube centered in x and y, standing on z 0
module _CenteredCube( size )
{
    translate([ -size.x / 2, -size.y / 2, 0 ])
        cube( size );
}

// each guide, out from the strip ring above the top row
module _CoreGuides()
{
    for( angle = core_guide_angle_list )
        _ArcSweep( angle, core_guide_angle )
            polygon([
                [ strip_ring_outer_r - DIFFERENCE_CLEARANCE, core_guide_bottom_z ],
                [ core_guide_tip_r, core_guide_tip_bottom_z ],
                [ core_guide_tip_r, core_guide_tip_bottom_z + core_guide_face_h ],
                [ core_guide_tip_r - core_guide_chamfer, core_guide_top_z ],
                [ strip_ring_outer_r - DIFFERENCE_CLEARANCE, core_guide_top_z ]
                ]);
}

// each lock's post up from the floor's rim, with the tooth sticking out of the top of it
module _LockLugs()
{
    for( lock_angle = lock_angle_list )
        _ArcSweep( lock_angle + lock_tooth_offset_angle, lock_tooth_angle )
        {
            translate([ core_r - lock_post_t, core_floor_h - DIFFERENCE_CLEARANCE ])
                square([ lock_post_t, lock_tooth_top_z - core_floor_h + DIFFERENCE_CLEARANCE ]);

            translate([ core_r - DIFFERENCE_CLEARANCE, lock_tooth_bottom_z ])
                square([ lock_tooth_outer_r - core_r + DIFFERENCE_CLEARANCE, lock_tooth_h ]);
        }
}

// a round bar across the ring, centered on its top edge, so it leaves a half round notch
module _StripLeadNotch()
{
    notch_start_r = strip_ring_inner_r - strip_lead_notch_r;
    notch_end_r = strip_ring_outer_r + strip_ledge_depth + strip_lead_notch_r;

    rotate([ 0, 0, strip_lead_notch_angle ])
        translate([ 0, -notch_start_r, strip_ring_top_z ])
            rotate([ 90, 0, 0 ])
                cylinder( r = strip_lead_notch_r, h = notch_end_r - notch_start_r );
}

// a row's lower and upper ledges, from the bottom of the lower one; they reach a hair into the ring
module _StripLedges()
{
    for( ledge_z = [ 0, strip_ledge_h + strip_row_slot_h ] )
        translate([ 0, 0, ledge_z ])
            difference()
            {
                cylinder( r = strip_ring_outer_r + strip_ledge_depth, h = strip_ledge_h );

                translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                    cylinder(
                        r = strip_ring_outer_r - DIFFERENCE_CLEARANCE,
                        h = strip_ledge_h + DIFFERENCE_CLEARANCE * 2
                        );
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
                _WrappedText( text_top_line, text_top_font_size, text_top_bold );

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
// right from outside; it's extruded from the center out past the wall; bold grows each letter's
// outline by that much, and its spacing to match
module _WrappedText( text_string, font_size, bold = 0 )
{
    advance_list = [ for( advance = _TextAdvanceList( text_string, font_size ) ) advance + bold * 2 ];
    total_x = SumList( advance_list );

    for( i = [ 0 : len( text_string ) - 1 ] )
    {
        // distance along the outside of the wall from the middle of the line to this character
        arc_x = SumTo( advance_list, i ) + advance_list[ i ] / 2 - total_x / 2;

        rotate([ 0, 0, arc_x / base_r * 180 / PI ])
            rotate([ 90, 0, 0 ])
                linear_extrude( base_r + base_wall )
                    offset( r = bold )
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
