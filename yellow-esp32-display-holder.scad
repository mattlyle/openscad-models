include <modules/utils.scad>
include <modules/text-label.scad>

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// measurements

// Hosyond 4.0" ESP32-32E display (QDtech E32R40T, resistive touch), from the E32R40T_Size.pdf
// outline drawing in the manufacturer's data pack; x is the short side, the usb port is at -y
pcb_x = 60.88;
pcb_y = 111.11;
pcb_z = 1.6;

// the lcd glass is as wide as the pcb; the touch panel on top is 0.2 smaller each side
display_x = 60.88;
display_y = 94.57;

// pcb front to the top of the touch panel: back tape 0.5, lcd 2.5, touch panel 1.05
display_z = 4.05;

// pcb end to the glass, the same at both ends
display_offset_y = 8.27;

mounting_hole_r = 3.2 / 2;
mounting_hole_offset_x = 3.8;
mounting_hole_offset_y = 3.5;

// tallest part on the back of the pcb, 5.09 from the pcb front less the pcb
back_components_z = 5.09 - 1.6;

// the type-c port is centered on the pcb in x; its height above the pcb back is an estimate
usb_center_offset_z = 1.6;

// the cable's plug, measured
usb_plug_x = 11.0;
usb_plug_y = 28.0;
usb_plug_z = 6.0;

// the stylus is 87 long in the datasheet; this much of it goes into the tube, the rest sticks out
stylus_d = 5.0;
stylus_y = 76.0;
stylus_notch_y = 2.0;

kegerator_rail_bar_r = 16.0 / 2;
kegerator_rail_bar_offset_z = 27.5;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print";
// render_mode = "print-art";
// render_mode = "print-3mf";
// render_mode = "print-back";

// how far the display glass sticks out past the front of the plate, 0 is flush
display_protrusion_z = 0.0;

wall = 2.4;
corner_r = 3.0;

// the front's edges along the top end and both sides are rounded this much, smaller than the
// corners; the bottom end's edge stays square, where the stand's face carries on from it
front_edge_rounding_r = 1.2;

// and the back's, the same way; the bottom end's edge there is covered by the stand. It matches
// the rim beside the back's rebate, so the rounding ends right at the back plate's edge
back_edge_rounding_r = 1.2;

// room around the board and the plug
board_clearance = 0.3;

// M3 screws go in from the back, head flush in the back plate, down a tube that presses on the
// pcb pad (5.6 around each hole, clear of components), and self-tap into pilot holes in the plate;
// so each one clamps the board and holds the back on
screw_length = 8.0;
screw_head_r = 5.6 / 2;
screw_head_z = 2.0;
screw_pilot_r = 2.5 / 2;
screw_shaft_clearance_r = 3.4 / 2;
screw_pad_r = 5.6 / 2;

// printed holes come out small; added to the radius of the screw hole through the back and of
// the screw hole in the front
screw_back_hole_extra_r = 0.2;
screw_front_hole_extra_r = 0.1;

// pilot hole depth past the screw tip, and the skin left on the front face
screw_pilot_tip_z = 0.5;
screw_front_skin_z = 1.0;

// plate under each screw head
back_screw_floor_z = 0.8;

// the back plate sits in a rebate in the wall tops; gap over the tallest component, and fit
// clearance
back_components_gap_z = 0.3;
back_clearance = 0.2;

// room around each screw head in the back plate
screw_head_clearance = 0.3;

// how far the back floats above the holder in the preview
back_preview_lift_z = 15.0;

// and off the back of the holder on the stand, to show it going on
stand_preview_back_lift_z = 10.0;

// room around the stylus
stylus_clearance = 0.5;

stand_angle = 25;
stand_screen_offset_z = 26;

// the gap between the back of the holder and the front of the rail, at the rail's center height
stand_screen_bar_offset = 16;

// thickness of the stand along the floor
stand_floor_z = 3.0;

// the stand hooks under the kegerator's rail to anchor it on the slippery shelf: a cradle hugs
// the rail's bottom half with this much room, inside a wall this thick, and ramps down to the
// floor this far in front of and behind it
stand_rail_clearance = 0.3;
stand_rail_wall = 3.0;
stand_rail_ramp_y = 15.0;

// under the holder the stand is inset by the holder's corner rounding on each side; behind it, it
// flares out to this much wider than the holder on each side at the back
stand_flare_x = 10.0;

// a picture inlaid in a second color, flush, into the space below the screen: the holder's strip
// under the display window and the stand's front face below it, which are one flat face. It's
// Microsoft's Fluent Emoji clinking beer mugs (MIT), as tall as this share of that space, and this
// deep, 3 layers at 0.2
stand_art_svg = "assets/fluent-emoji-clinking-beer-mugs.svg";
stand_art_fill = 0.8;
stand_art_depth = 0.6;

holder_color = "orange";
stand_art_color = "black";

// the rail in the preview runs this far past each side of the holder
kegerator_rail_preview_extra_x = 20.0;
kegerator_rail_preview_color = "silver";
kegerator_rail_preview_alpha = 0.5;

// the preview shows the holder standing as it sits on the stand, then the holder with the board
// and back, then the holder alone, then the back alone
preview_spacing = 30.0;

board_preview_color = "yellow";
board_preview_alpha = 0.5;

// the standing preview shows the screen the way it looks, solid black
stand_preview_screen_color = "black";

// the version is engraved into the inside of the holder and the back, where nothing touches it
version_label_font = "Liberation Sans:style=Bold";
version_label_font_size = 4;
version_label_depth = 0.4;
version_label_area_x = 20;
version_label_area_y = 6;

// THIS IS AUTO UPDATED BY THE BUILD SCRIPT - DO NOT EDIT
BUILD_SCRIPT_VERSION = "v3";

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// calculations

$fn = $preview ? 32 : 128;

// the board's front faces down on the bed; the display fills the window in the plate
plate_z = display_z - display_protrusion_z;

inset = wall + board_clearance;

holder_x = pcb_x + inset * 2;
holder_y = pcb_y + inset * 2;
back_z = screw_head_z + back_screw_floor_z;

// the tubes under the back plate reach the pcb back
screw_tube_z = back_components_z + back_components_gap_z;

holder_z = plate_z + pcb_z + screw_tube_z + back_z;

stylus_bore_r = stylus_d / 2 + stylus_clearance;

// the stylus tube is in the block on the -x side, next to the holder's wall, with a wall on its
// far side; the +x side gets a solid block this wide to balance it
side_block_x = stylus_bore_r * 2 + wall;

holder_total_x = holder_x + side_block_x * 2;

rebate_inset = wall / 2;
rebate_r = corner_r - rebate_inset;

back_offset = rebate_inset + back_clearance;
back_x = holder_x - back_offset * 2;
back_y = holder_y - back_offset * 2;

// the screw runs from under its head, through the floor, tube and pcb, then into the plate
screw_engagement_z = screw_length - back_screw_floor_z - screw_tube_z - pcb_z;
screw_pilot_z = screw_engagement_z + screw_pilot_tip_z;

assert(
    screw_pilot_z <= plate_z - screw_front_skin_z,
    str(
        "M3x", screw_length, " needs a ", screw_pilot_z, " deep pilot hole, the plate only has ",
        plate_z - screw_front_skin_z, " before the front face"
        )
    );

// the four mounting hole centers, from the holder corner
screw_location_list = [
    for( x = [ inset + mounting_hole_offset_x, inset + pcb_x - mounting_hole_offset_x ] )
        for( y = [ inset + mounting_hole_offset_y, inset + pcb_y - mounting_hole_offset_y ] )
            [ x, y ]
    ];

preview_step_x = holder_total_x + preview_spacing;

// standing on its usb end and tipped back, the back edge of that end is the lowest point
stand_holder_lift_z = stand_screen_offset_z + holder_z * sin( stand_angle );

// in the standing frame: the bottom edge of the holder's front is at y = 0, z =
// stand_holder_lift_z, and its bottom back edge is at stand_holder_back_y, stand_screen_offset_z
stand_holder_back_y = holder_z * cos( stand_angle );

// the stand's front carries the screen's front face on down to the floor
stand_front_y = -stand_holder_lift_z * tan( stand_angle );

stand_rail_r = kegerator_rail_bar_r + stand_rail_clearance;
stand_rail_outer_r = stand_rail_r + stand_rail_wall;
stand_rail_center_z = kegerator_rail_bar_offset_z + kegerator_rail_bar_r;
stand_rail_center_y =
    stand_holder_back_y
    + ( stand_rail_center_z - stand_screen_offset_z ) * tan( stand_angle )
    + stand_screen_bar_offset
    + kegerator_rail_bar_r;

stand_back_y = stand_rail_center_y + stand_rail_outer_r + stand_rail_ramp_y;

// the most times a line through the stand's side profile crosses into it (the block, the cradle's
// two walls); the preview draws holes in the stand's extrusion without this
stand_profile_convexity = 4;

// the tallest point of the stand, under the holder's front or at the top of the cradle
stand_top_z = max( stand_holder_lift_z, stand_rail_center_z ) + DIFFERENCE_CLEARANCE;

// the cable leaves the plug along the floor and out the back, in a channel this tall that stops
// short of the stand's front face, leaving a wall in front of it
stand_usb_channel_z = usb_plug_z + board_clearance * 2;

// the stand's front edge on the floor is rounded by the holder's corner rounding; this is the
// center of that rounding, where it touches both the floor and the sloped front
stand_front_round_y = stand_front_y + corner_r / tan( ( 90 - stand_angle ) / 2 );

// the wall in front of the channel is measured from the sloped front at the channel's top, and
// from the rounding at the floor, whichever leaves more
stand_usb_channel_front_y = max(
    ( stand_usb_channel_z - stand_holder_lift_z ) * tan( stand_angle ) + wall,
    stand_front_round_y + wall
    );

// the flat part of the stand's front face, measured along the face from the holder's usb end down
// to where the rounding at the floor starts
stand_face_y =
    stand_holder_lift_z / cos( stand_angle ) - corner_r / tan( ( 90 - stand_angle ) / 2 );

// the space below the screen runs from the bottom of the display window down the stand's face;
// the picture is centered in it
display_window_bottom_y = inset + display_offset_y - board_clearance;
stand_art_center_y = ( display_window_bottom_y - stand_face_y ) / 2;
stand_art_size = ( display_window_bottom_y + stand_face_y ) * stand_art_fill;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    _StandPreview();

    translate([ preview_step_x, 0, 0 ])
        _HolderWithBack( back_lift_z = back_preview_lift_z );

    translate([ preview_step_x * 2, 0, 0 ])
        HolderWithStand();

    translate([ preview_step_x * 3 + back_offset, back_offset, 0 ])
        Back();
}
else if( render_mode == "print" )
{
    HolderWithStand();
}
else if( render_mode == "print-art" )
{
    StandArt();
}
else if( render_mode == "print-3mf" )
{
    color( holder_color )
        HolderWithStand();

    color( stand_art_color )
        StandArt();
}
else if( render_mode == "print-back" )
{
    Back();
}
else
{
    assert( false, str( "Unknown render mode: ", render_mode ) );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the front of the holder: a frame the board drops into from the back, pcb front against the plate
module Holder()
{
    difference()
    {
        _HolderBody();

        _StylusTube();

        _BoardCavity();

        _DisplayWindow();

        _UsbSlot();

        _BackRebate();

        _ScrewPilotHoles();

        // in the strip of plate between the display window and the end of the board, away from
        // the usb end
        translate([
            holder_x / 2,
            inset + board_clearance + ( display_offset_y + display_y + pcb_y ) / 2,
            plate_z - version_label_depth
            ])
            _VersionLabel( version_label_depth + DIFFERENCE_CLEARANCE );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the holder with the stand on its usb end, as one part, printed like the holder: front down. The
// stand's front carries on the holder's front face, so it lies on the bed too. The stand is
// modelled standing, so it's turned back into the holder's frame by undoing _StandPreview's
// placement, step by step in reverse
module HolderWithStand()
{
    difference()
    {
        union()
        {
            Holder();

            rotate([ -90, 0, 0 ])
                rotate([ 0, 0, -180 ])
                    rotate([ stand_angle, 0, 0 ])
                        translate([ -holder_x, 0, -stand_holder_lift_z ])
                            _Stand();
        }

        // the picture's pocket, open on the stand's front face
        translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
            StandArt( depth = stand_art_depth + DIFFERENCE_CLEARANCE );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the picture inlaid into the space below the screen, which lies on the bed with the holder front;
// printed in its own color, it fills the pocket HolderWithStand leaves for it. It's mirrored
// because it's seen through the bed side, from the front of the stand
module StandArt( depth = stand_art_depth )
{
    translate([ holder_x / 2, stand_art_center_y, 0 ])
        mirror([ 1, 0, 0 ])
            linear_extrude( depth )
                resize([ 0, stand_art_size ], auto = true )
                    import( stand_art_svg, center = true );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// closes the back and holds the board; modelled as printed, outer face on the bed with the screw
// heads recessed into it and a tube over each hole pad rising from the inside
module Back()
{
    difference()
    {
        union()
        {
            _RoundedBlock( x = back_x, y = back_y, z = back_z, r = rebate_r - back_clearance );

            for( location = screw_location_list )
            {
                translate([
                    location.x - back_offset,
                    location.y - back_offset,
                    back_z - DIFFERENCE_CLEARANCE
                    ])
                    cylinder( r = screw_pad_r, h = screw_tube_z + DIFFERENCE_CLEARANCE );
            }
        }

        for( location = screw_location_list )
        {
            translate([ location.x - back_offset, location.y - back_offset, -DIFFERENCE_CLEARANCE ])
            {
                cylinder(
                    r = screw_head_r + screw_head_clearance,
                    h = screw_head_z + DIFFERENCE_CLEARANCE
                    );

                cylinder(
                    r = screw_shaft_clearance_r + screw_back_hole_extra_r,
                    h = back_z + screw_tube_z + DIFFERENCE_CLEARANCE * 2
                    );
            }
        }

        translate([ back_x / 2, back_y / 2, back_z - version_label_depth ])
            _VersionLabel( version_label_depth + DIFFERENCE_CLEARANCE );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the holder with the board in and the back lifted off it by stand_preview_back_lift_z, standing
// on its usb end with the screen facing -y, tipped back by stand_angle with its lowest edge
// stand_screen_offset_z off the ground; the stylus tube ends up on the right, looking at the screen
module _StandPreview()
{
    // in the print colors, with the screen black
    translate([ holder_x, 0, stand_holder_lift_z ])
        rotate([ -stand_angle, 0, 0 ])
            rotate([ 90, 0, 180 ])
                _HolderWithBack(
                    back_lift_z = stand_preview_back_lift_z,
                    parts_color = holder_color,
                    board_color = stand_preview_screen_color,
                    board_alpha = 1
                    );

    color( holder_color )
        _Stand();

    // the picture, nudged out of the stand's face so it shows in front of it
    color( stand_art_color )
        translate([ holder_x, 0, stand_holder_lift_z ])
            rotate([ -stand_angle, 0, 0 ])
                rotate([ 90, 0, 180 ])
                    translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                        StandArt();

    _KegeratorRailPreview();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the kegerator's rail the stand tucks under, across the full width and past both sides; its
// underside is kegerator_rail_bar_offset_z off the floor
module _KegeratorRailPreview()
{
    color( kegerator_rail_preview_color, kegerator_rail_preview_alpha )
        translate([
            -side_block_x - kegerator_rail_preview_extra_x,
            stand_rail_center_y,
            stand_rail_center_z
            ])
            rotate([ 0, 90, 0 ])
                cylinder(
                    r = kegerator_rail_bar_r,
                    h = holder_total_x + kegerator_rail_preview_extra_x * 2
                    );
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// in the standing frame: its side profile run across, trimmed to the holder's width less its
// corner rounding on each side under the holder, then flaring out from the holder's back edge to
// stand_flare_x past each side at the back; with the usb plug's pocket, the cable channel and the
// room behind the back cut out
module _Stand()
{
    difference()
    {
        intersection()
        {
            translate([ -side_block_x - stand_flare_x, 0, 0 ])
                rotate([ 90, 0, 90 ])
                    linear_extrude(
                        height = holder_total_x + stand_flare_x * 2,
                        convexity = stand_profile_convexity
                        )
                        _StandProfile();

            translate([ 0, 0, -DIFFERENCE_CLEARANCE ])
                linear_extrude( height = stand_top_z + DIFFERENCE_CLEARANCE * 2 )
                    polygon([
                        [ -side_block_x + corner_r, stand_front_y - DIFFERENCE_CLEARANCE ],
                        [
                            holder_x + side_block_x - corner_r,
                            stand_front_y - DIFFERENCE_CLEARANCE
                            ],
                        [ holder_x + side_block_x - corner_r, stand_holder_back_y ],
                        [
                            holder_x + side_block_x + stand_flare_x,
                            stand_back_y + DIFFERENCE_CLEARANCE
                            ],
                        [ -side_block_x - stand_flare_x, stand_back_y + DIFFERENCE_CLEARANCE ],
                        [ -side_block_x + corner_r, stand_holder_back_y ]
                        ]);
        }

        _StandUsbCut();

        _StandBackAccessCut();
    }
}

// keeps the space behind the holder clear so the back can go on and its screws can be reached:
// the back's outline carried straight out from the back face, past the far end of the stand;
// placed the same way as the holder in _StandPreview. It starts halfway into the back and sits
// halfway between the back's edge and the rebate's wall, so none of its faces lie on the back's or
// the rebate's (they flicker in the preview where they do)
module _StandBackAccessCut()
{
    inset_xy = rebate_inset + back_clearance / 2;

    translate([ holder_x, 0, stand_holder_lift_z ])
        rotate([ -stand_angle, 0, 0 ])
            rotate([ 90, 0, 180 ])
                translate([ inset_xy, inset_xy, holder_z - back_z / 2 ])
                    _RoundedBlock(
                        x = holder_x - inset_xy * 2,
                        y = holder_y - inset_xy * 2,
                        z = back_z / 2 + stand_back_y - stand_front_y + stand_top_z,
                        r = rebate_r - back_clearance / 2
                        );
}

// the plug's pocket, placed the same way as the holder in _StandPreview: the holder's usb slot
// carried on down the plug's length, open out the back like the slot, reaching up into the slot;
// and a channel along the floor from it out the back for the cable
module _StandUsbCut()
{
    slot_z = plate_z + pcb_z + usb_center_offset_z - usb_plug_z / 2 - board_clearance;

    translate([ holder_x, 0, stand_holder_lift_z ])
        rotate([ -stand_angle, 0, 0 ])
            rotate([ 90, 0, 180 ])
                translate([
                    holder_x / 2 - usb_plug_x / 2 - board_clearance,
                    inset - usb_plug_y - board_clearance,
                    slot_z
                    ])
                    cube([
                        usb_plug_x + board_clearance * 2,
                        usb_plug_y - inset + board_clearance + DIFFERENCE_CLEARANCE * 2,
                        holder_z - slot_z + DIFFERENCE_CLEARANCE
                        ]);

    translate([
        holder_x / 2 - usb_plug_x / 2 - board_clearance,
        stand_usb_channel_front_y,
        -DIFFERENCE_CLEARANCE
        ])
        cube([
            usb_plug_x + board_clearance * 2,
            stand_back_y - stand_usb_channel_front_y + DIFFERENCE_CLEARANCE,
            stand_usb_channel_z + DIFFERENCE_CLEARANCE
            ]);
}

// the side of the stand, drawn with y across and z up: a block under the holder's usb end whose
// front carries on the screen's front face, a floor running back, and the cradle under the rail
module _StandProfile()
{
    // under the holder's usb end, front to back; its top reaches DIFFERENCE_CLEARANCE up into the
    // holder's end, along the holder, so the two join. The hull around the rounding's circle
    // rounds the front edge on the floor, the circle touching the sloped front
    hull()
    {
        translate([ stand_front_round_y, corner_r ])
            circle( r = corner_r );

        polygon([
            [
                DIFFERENCE_CLEARANCE * sin( stand_angle ),
                stand_holder_lift_z + DIFFERENCE_CLEARANCE * cos( stand_angle )
                ],
            [
                stand_holder_back_y + DIFFERENCE_CLEARANCE * sin( stand_angle ),
                stand_screen_offset_z + DIFFERENCE_CLEARANCE * cos( stand_angle )
                ],
            [ stand_holder_back_y + DIFFERENCE_CLEARANCE * sin( stand_angle ), 0 ]
            ]);
    }

    // fills the valley between that block and the cradle, from the holder's bottom back edge up
    // to the front of the cradle at the rail's center height
    polygon([
        [ stand_holder_back_y, 0 ],
        [ stand_holder_back_y, stand_screen_offset_z ],
        [ stand_rail_center_y - stand_rail_outer_r, stand_rail_center_z ],
        [ stand_rail_center_y - stand_rail_outer_r, 0 ]
        ]);

    // starts at the back of the block, so it doesn't stick out past the sloped front
    translate([ stand_holder_back_y, 0 ])
        square([ stand_back_y - stand_holder_back_y, stand_floor_z ]);

    // ramps up from the floor around the rail's bottom half, up to its center height
    difference()
    {
        intersection()
        {
            hull()
            {
                translate([ stand_rail_center_y - stand_rail_outer_r - stand_rail_ramp_y, 0 ])
                    square([ ( stand_rail_outer_r + stand_rail_ramp_y ) * 2, stand_floor_z ]);

                translate([ stand_rail_center_y, stand_rail_center_z ])
                    circle( r = stand_rail_outer_r );
            }

            translate([ stand_front_y, 0 ])
                square([ stand_back_y - stand_front_y, stand_rail_center_z ]);
        }

        translate([ stand_rail_center_y, stand_rail_center_z ])
            circle( r = stand_rail_r );
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the holder with the board in it and the back on top, lifted by back_lift_z; parts_color colors
// the holder and the back (left undef, they get OpenSCAD's default), board_color the board
module _HolderWithBack(
    back_lift_z,
    parts_color = undef,
    board_color = board_preview_color,
    board_alpha = board_preview_alpha
    )
{
    _Colored( parts_color )
        Holder();

    _BoardPreview( board_color = board_color, board_alpha = board_alpha );

    _Colored( parts_color )
        translate([ back_offset + back_x, back_offset, holder_z + back_lift_z ])
            rotate([ 0, 180, 0 ])
                Back();
}

// colors its children, or leaves them alone when there's no color
module _Colored( c )
{
    if( is_undef( c ) )
        children();
    else
        color( c )
            children();
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

// the holder's solid outside, with the side blocks: its outline run up the full height, with the
// edges of the front and the back rounded along the top end and both sides
module _HolderBody()
{
    intersection()
    {
        hull()
        {
            translate([ 0, 0, front_edge_rounding_r ])
                linear_extrude( height = holder_z - front_edge_rounding_r - back_edge_rounding_r )
                    _HolderOutline();

            translate([ 0, 0, front_edge_rounding_r ])
                _RoundedEdge( front_edge_rounding_r );

            translate([ 0, 0, holder_z - back_edge_rounding_r - DIFFERENCE_CLEARANCE ])
                _RoundedEdge( back_edge_rounding_r );
        }

        linear_extrude( height = holder_z )
            _HolderOutline();
    }
}

// a thin slice of the outline whose edge is rounded by r, centered on the slice: a ball rolled
// around the outline shrunk by r puts back the full outline. The shrunk outline is stretched down
// past the bottom end first, so that end's edge stays square once _HolderBody trims it
module _RoundedEdge( r )
{
    minkowski()
    {
        linear_extrude( height = DIFFERENCE_CLEARANCE )
            hull()
            {
                offset( r = -r )
                    _HolderOutline();

                translate([ 0, -r * 2 ])
                    offset( r = -r )
                        _HolderOutline();
            }

        sphere( r = r );
    }
}

// the holder and its side blocks seen from the front: one rounded rectangle
module _HolderOutline()
{
    translate([ -side_block_x, 0 ])
        offset( r = corner_r )
            offset( delta = -corner_r )
                square([ holder_total_x, holder_y ]);
}

// down from the top end, closed at the bottom; a teardrop so it prints on its side without support
module _StylusTube()
{
    translate([ -stylus_bore_r, holder_y + DIFFERENCE_CLEARANCE, holder_z / 2 ])
        rotate([ 90, 0, 0 ])
            linear_extrude( height = stylus_y + stylus_notch_y + DIFFERENCE_CLEARANCE )
                Teardrop( stylus_bore_r );

    // the notch at the top end, from the tube's center toward the front
    translate([
        -stylus_bore_r * 2,
        holder_y - stylus_notch_y,
        holder_z / 2 - stylus_bore_r * 1.5
        ])
        cube([
            stylus_bore_r * 2,
            stylus_notch_y + DIFFERENCE_CLEARANCE,
            stylus_bore_r * 1.5
            ]);
}

module _BoardCavity()
{
    translate([ wall, wall, plate_z ])
        cube([ pcb_x + board_clearance * 2, pcb_y + board_clearance * 2, holder_z ]);
}

module _DisplayWindow()
{
    translate([ wall, inset + display_offset_y - board_clearance, -DIFFERENCE_CLEARANCE ])
        cube([
            display_x + board_clearance * 2,
            display_y + board_clearance * 2,
            plate_z + DIFFERENCE_CLEARANCE * 2
            ]);
}

// opens through the usb end wall and out the back
module _UsbSlot()
{
    slot_z = plate_z + pcb_z + usb_center_offset_z - usb_plug_z / 2 - board_clearance;

    translate([
        holder_x / 2 - usb_plug_x / 2 - board_clearance,
        -DIFFERENCE_CLEARANCE,
        slot_z
        ])
        cube([
            usb_plug_x + board_clearance * 2,
            inset + DIFFERENCE_CLEARANCE * 2,
            holder_z - slot_z + DIFFERENCE_CLEARANCE
            ]);
}

// leaves a ledge on the wall for the back plate to sit on
module _BackRebate()
{
    translate([ rebate_inset, rebate_inset, holder_z - back_z ])
        _RoundedBlock(
            x = holder_x - rebate_inset * 2,
            y = holder_y - rebate_inset * 2,
            z = back_z + DIFFERENCE_CLEARANCE,
            r = rebate_r
            );
}

// down from the plate's back face, under each mounting hole
module _ScrewPilotHoles()
{
    for( location = screw_location_list )
    {
        translate([ location.x, location.y, plate_z - screw_pilot_z ])
            cylinder(
                r = screw_pilot_r + screw_front_hole_extra_r,
                h = screw_pilot_z + DIFFERENCE_CLEARANCE
                );
    }
}

// the board as it sits in the holder, front down; nudged off the holder's faces to avoid z-fighting
module _BoardPreview( board_color = board_preview_color, board_alpha = board_preview_alpha )
{
    color( board_color, board_alpha )
    {
        translate([ inset, inset, plate_z + DIFFERENCE_CLEARANCE ])
            cube([ pcb_x, pcb_y, pcb_z - DIFFERENCE_CLEARANCE * 2 ]);

        translate([
            inset,
            inset + display_offset_y,
            plate_z - display_z + DIFFERENCE_CLEARANCE
            ])
            cube([ display_x, display_y, display_z ]);

        // the cable's plug, sticking out of the usb end past the pcb edge
        translate([
            inset + pcb_x / 2 - usb_plug_x / 2,
            inset - usb_plug_y,
            plate_z + pcb_z + usb_center_offset_z - usb_plug_z / 2
            ])
            cube([ usb_plug_x, usb_plug_y, usb_plug_z ]);
    }
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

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

module _RoundedBlock( x, y, z, r )
{
    linear_extrude( height = z )
        offset( r = r )
            offset( delta = -r )
                square([ x, y ]);
}

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
