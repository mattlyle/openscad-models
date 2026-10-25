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
usb_plug_z = 6.0;

// the stylus is 87 long in the datasheet; this much of it goes into the tube, the rest sticks out
stylus_d = 5.0;
stylus_y = 76.0;
stylus_notch_y = 2.0;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// settings

render_mode = "preview";
// render_mode = "print";
// render_mode = "print-back";

// how far the display glass sticks out past the front of the plate, 0 is flush
display_protrusion_z = 0.0;

wall = 2.4;
corner_r = 3.0;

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

// room around the stylus
stylus_clearance = 0.5;

// the preview shows the holder with the board and back, then the holder alone, then the back alone
preview_spacing = 10.0;

board_preview_color = "yellow";
board_preview_alpha = 0.5;

// the version is engraved into the inside of the holder and the back, where nothing touches it
version_label_font = "Liberation Sans:style=Bold";
version_label_font_size = 4;
version_label_depth = 0.4;
version_label_area_x = 20;
version_label_area_y = 6;

// THIS IS AUTO UPDATED BY THE BUILD SCRIPT - DO NOT EDIT
BUILD_SCRIPT_VERSION = "v1";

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

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// models

if( render_mode == "preview" )
{
    Holder();

    _BoardPreview();

    translate([ back_offset + back_x, back_offset, holder_z + back_preview_lift_z ])
        rotate([ 0, 180, 0 ])
            Back();

    translate([ holder_total_x + preview_spacing, 0, 0 ])
        Holder();

    translate([ ( holder_total_x + preview_spacing ) * 2 + back_offset, back_offset, 0 ])
        Back();
}
else if( render_mode == "print" )
{
    Holder();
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
        union()
        {
            _RoundedBlock( x = holder_x, y = holder_y, z = holder_z, r = corner_r );

            _SideBlock( x = holder_x - corner_r * 2 );

            _SideBlock( x = -side_block_x );
        }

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

// the full length of the holder; reaches inside it to hide its rounded corners, the board cavity
// cuts out the overlap
module _SideBlock( x )
{
    translate([ x, 0, 0 ])
        _RoundedBlock(
            x = side_block_x + corner_r * 2,
            y = holder_y,
            z = holder_z,
            r = corner_r
            );
}

// down from the top end, closed at the bottom; a teardrop so it prints on its side without support
module _StylusTube()
{
    translate([ -stylus_bore_r, holder_y + DIFFERENCE_CLEARANCE, holder_z / 2 ])
        rotate([ 90, 0, 0 ])
            linear_extrude( height = stylus_y + stylus_notch_y + DIFFERENCE_CLEARANCE )
                Teardrop( stylus_bore_r );

    translate([
        -stylus_bore_r * 2,
        holder_y - stylus_notch_y,
        holder_z / 2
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
module _BoardPreview()
{
    color( board_preview_color, board_preview_alpha )
    {
        translate([ inset, inset, plate_z + DIFFERENCE_CLEARANCE ])
            cube([ pcb_x, pcb_y, pcb_z - DIFFERENCE_CLEARANCE * 2 ]);

        translate([
            inset,
            inset + display_offset_y,
            plate_z - display_z + DIFFERENCE_CLEARANCE
            ])
            cube([ display_x, display_y, display_z ]);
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
