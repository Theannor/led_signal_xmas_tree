// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Flower pot for the ESP32 D1 mini (pot_d1_mini) or the ESP32-S3 Super Mini (pot_s3_mini) with seat and snap-fit noses for the lid
// Origin: center of the underside, USB side points toward +y

include <defines.scad>
use <fonts/Space_Mono/SpaceMono-Bold.ttf>
use <fonts/Pathway_Gothic_One/PathwayGothicOne-Regular.ttf>

module pot() {
    // The spring leaf and the side tongues come last, they start in floor slots on the build plate
    union() {
    difference() {
        union() {
            difference() {
                pot_outer();
                pot_cavity();
            }
            // Material around the USB niche
            intersection() {
                pot_outer();
                usb_shape(d_usb_plug + 2*a_wall_thick, y_usb_inner, true);
            }
            // Rear corners of the holder are cut off at the outer side of the pot wall
            intersection() {
                pot_outer();
                esp_holder();
            }
            version_text();
            button_frame();
            lid_key();
            pot_ribs();

            // Snap-fit noses for the lid
            for (s = [-1, 1])
                translate([0, s*r_pot_seat, z_lid_seat + h_lid/2])
                    rotate([0, 90, 0]) cylinder(d = d_lid_nose, h = l_lid_nose, center = true);
        }

        // Room for the body of the button up to the lid seat, also cut into the pot wall
        button_place() translate([-x_button_pocket, -y_button_pocket, z_button_base])
            cube([2*x_button_pocket, 2*y_button_pocket, z_lid_seat - z_button_base + epsilon]);

        // Niche for the USB plug from the outside
        usb_shape(d_usb_plug, y_usb_face);

        // USB opening
        translate([0, (y_usb_inner + y_usb_face)/2, z_usb]) rotate([90, 0, 0])
            linear_extrude(height = a_usb_wall + 2*epsilon, center = true)
                usb_profile(h_usb);

        // Push-out hole with chamfer
        translate([0, y_press_hole, -epsilon]) {
            cylinder(d = d_press_hole, h = a_wall_thick + 2*epsilon);
            cylinder(d1 = d_press_hole + 2*c_pot, d2 = d_press_hole, h = c_pot);
        }

        // Logo on the underside, on the side away from the floor slots
        rotate([0, 0, 180]) mirror([1, 0, 0]) translate([0, -y_logo_pot, -epsilon])
            linear_extrude(height = a_logo_depth + epsilon)
                text(txt_logo, font = "Space Mono:style=Bold", size = h_logo, valign = "center", halign = "center");

        esp_holder_cut();
    }
    esp_spring();
    for (s = [-1, 1]) esp_nose_tongue(s);
    }
}

// Outer shape: cone, 45° transition and rim, chamfers at top and bottom
module pot_outer() {
    rotate_extrude($fn = fn_pot)
        polygon([
            [0, 0],
            [r_pot_bottom - c_pot, 0],
            [r_pot(c_pot), c_pot],
            [r_pot_body, z_pot_rim],
            [r_pot_rim, z_pot_rim + a_pot_rim],
            [r_pot_rim, h_pot - c_pot],
            [r_pot_rim - c_pot, h_pot],
            [0, h_pot]
        ]);
}

// Cavity: follows the cone, with the lid seat at the top
module pot_cavity() {
    r_top = r_pot_body - a_wall_thick;
    z_seat = z_lid_seat;

    rotate_extrude($fn = fn_pot)
        polygon([
            [0, a_wall_thick],
            [r_pot(a_wall_thick) - a_wall_thick, a_wall_thick],
            [r_top, z_pot_rim],
            [r_top, z_seat],
            [r_pot_seat, z_seat],
            [r_pot_seat, h_pot + epsilon],
            [0, h_pot + epsilon]
        ]);
}

// Slot in the xy plane, total height d, centered on the origin
module usb_profile(d) {
    hull()
        for (x = [-1, 1])
            translate([x*(w_usb - h_usb)/2, 0]) circle(d = d);
}

// Thin slice of the plug profile at y, optionally extended down to the underside
module usb_slice(d, y, dz = 0, to_floor = false) {
    translate([0, y, z_usb + dz]) rotate([90, 0, 0])
        linear_extrude(height = epsilon, center = true) {
            usb_profile(d);
            if (to_floor)
                translate([-(w_usb - h_usb + d)/2, -z_usb])
                    square([w_usb - h_usb + d, z_usb]);
        }
}

// Vertical back wall at y_back, toward the outside a horizontal floor and a 45° ceiling
module usb_shape(d, y_back, to_floor = false) {
    y_out = r_pot_rim + 1;
    hull() {
        usb_slice(d, y_back, 0, to_floor);
        usb_slice(d, y_out, 0, to_floor);
        usb_slice(d, y_out, y_out - y_back, to_floor);
    }
}

// Version number on the floor next to the board holder, readable with the board installed
module version_text() {
    translate([x_version + d_version/2, 0, a_wall_thick - epsilon]) rotate(90)
        linear_extrude(height = a_version_height + epsilon)
            text(txt_version_print, font = "Pathway Gothic One:style=Regular", size = h_version, valign = "center", halign = "center");
}

// Holder for the board, the USB edge rests against the inner wall of the niche.
// The pocket has room for the longest board, the spring leaf pushes every board forward,
// the noses on the side tongues hold it down.
module esp_holder() {
    h = z_esp_holder_top - a_wall_thick;
    l = l_esp_holder;

    translate([0, y_usb_inner - l/2 + epsilon, a_wall_thick + h/2 - epsilon])
    difference() {
        cube([w_esp_holder, l, h], center = true);
        // Space below the board
        translate([0, (l - l_esp_max)/2 + epsilon, 0])
            cube([w_esp - a_esp_overlap, l_esp_max, h + epsilon], center = true);
        // Space for the board and above it
        translate([0, (l - l_esp_max)/2 + epsilon, h - h_usb/2 - h_esp])
            cube([w_esp, l_esp_max, h + epsilon], center = true);
        // Remove the center section, only the side rails and the rear corner pieces remain
        cube([2*x_esp_corner, l + epsilon, h + epsilon], center = true);
    }
}

// Cuts in holder and floor, so that the spring leaf and the side tongues can move
module esp_holder_cut() {
    // Side tongues: the rail around them, without the support below the board, and the floor below them
    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) {
        translate([(w_esp - a_esp_overlap)/2 - epsilon, y_nose_rear - a_esp_nose_slot, a_wall_thick - epsilon])
            cube([x_nose_slot - (w_esp - a_esp_overlap)/2 + epsilon, y_nose_front - y_nose_rear + a_esp_nose_slot,
                z_esp_holder_top - a_wall_thick + 2*epsilon]);
        translate([w_esp/2 - a_esp_spring_gap, y_nose_rear - a_esp_nose_slot, -epsilon])
            cube([x_nose_slot - w_esp/2 + a_esp_spring_gap, y_nose_front - y_nose_rear + a_esp_nose_slot, a_wall_thick + 2*epsilon]);
    }
    // Spring leaf: floor slot along the leaf and its way backward, and below the bump
    translate([-x_esp_corner, y_spring_slot, -epsilon])
        cube([x_spring_tip + a_esp_spring_gap + x_esp_corner, y_spring_front + a_esp_spring_gap - y_spring_slot, a_wall_thick + 2*epsilon]);
    translate([x_spring_tip - 2*r_spring_bump - a_esp_spring_gap, y_spring_slot, -epsilon])
        cube([2*r_spring_bump + 2*a_esp_spring_gap, y_spring_front + r_spring_bump + a_esp_spring_gap - y_spring_slot, a_wall_thick + 2*epsilon]);
}

// Spring leaf behind the board, from the build plate up to the top of the holder
module esp_spring() {
    h = z_esp_holder_top;
    // Leaf, reaches into the rear corner piece at -x
    translate([-x_esp_corner - l_esp_clamp/2, y_spring_front - t_esp_spring, 0])
        cube([x_spring_tip + x_esp_corner + l_esp_clamp/2, t_esp_spring, h]);
    // Bump at the free end, full height at the board, below it narrows at 45°
    intersection() {
        translate([x_spring_tip - r_spring_bump, y_spring_front - t_esp_spring/2, 0]) union() {
            translate([0, 0, z_spring_bump]) cylinder(r = r_spring_bump, h = h - z_spring_bump, $fn = 48);
            z_cone = max(0, z_spring_bump - r_spring_bump);
            translate([0, 0, z_cone]) cylinder(r1 = r_spring_bump - (z_spring_bump - z_cone), r2 = r_spring_bump,
                h = z_spring_bump - z_cone + epsilon, $fn = 48);
            cylinder(r = t_esp_spring/2, h = h);
        }
        translate([x_spring_tip - 2*r_spring_bump, y_spring_front - t_esp_spring, 0])
            cube([2*r_spring_bump, r_spring_bump + t_esp_spring, h]);
    }
}

// Side tongue at +x (s = 1) or -x (s = -1), fixed at its front end, with the nose for the board at the top
module esp_nose_tongue(s) {
    mirror([s < 0 ? 1 : 0, 0, 0]) {
        translate([w_esp/2, y_nose_rear, 0])
            cube([a_wall_thin, l_esp_nose + epsilon, z_esp_holder_top]);
        // Nose on the inner side from the top of the board up to the top of the holder, rounded at both ends
        hull()
            for (z = [z_esp_top + a_esp_clamp/2, z_esp_holder_top - a_esp_clamp/2])
                translate([w_esp/2, y_nose_rear, z])
                    rotate([-90, 0, 0]) cylinder(d = a_esp_clamp, h = l_esp_nose, $fn = 24);
    }
}

// Moves the children from the button center to its place in the pot, x points outward along the radius
module button_place() {
    rotate(a_button) translate([r_button, 0, 0]) children();
}

// Holder of the push button below the lid, open at the top, so the button can be put on with the wires soldered on
// A rib between the pin rows carries the body, its underside falls at 45° toward the pot wall
// A stop at its inner end and the pot wall hold the button along the radius, the hole in the lid holds its stem across
// A guide on each side, the same bracket without the stop, leads pins and wires down and limits the wobble of the button
module button_frame() {
    x_out = r_pot_rim - r_button;
    z_in = z_button_base - a_wall_thick;    // Underside at the inner end
    z_out = z_in - (x_out + x_button_frame);

    intersection() {
        pot_outer();
        button_place() rotate([90, 0, 0]) {
            linear_extrude(height = w_button_web, center = true)
                polygon([
                    [-x_button_frame, z_in],
                    [-x_button_frame, z_lid_seat],
                    [-x_button_pocket, z_lid_seat],
                    [-x_button_pocket, z_button_base],
                    [x_out, z_button_base],
                    [x_out, z_out]
                ]);
            for (s = [-1, 1])
                translate([0, 0, s*(w_button_web/2 + a_button_guide + t_button_guide/2)])
                    linear_extrude(height = t_button_guide, center = true)
                        polygon([
                            [-x_button_frame, z_in],
                            [-x_button_frame, z_button_base],
                            [x_out, z_button_base],
                            [x_out, z_out]
                        ]);
        }
    }
}

// Vertical rib on the pot wall above the lid seat, opposite the button, engages the notch of the lid
module lid_key() {
    rotate(a_lid_key) translate([r_pot_seat - d_lid_key, -w_lid_key/2, z_lid_seat - epsilon])
        cube([d_lid_key + a_wall_thin, w_lid_key, h_lid + epsilon]);
}

// Vertical crush ribs on the pot wall at the lid seat, they squeeze the edge of the lid and center it without play,
// also lids without crush ribs. They stand on the seat, the 45° lead-in at their upper end ends flush with the top face of the lid.
module pot_ribs() {
    x_tip = r_pot_seat - a_lid_gap - d_lid_rib;  // Inner edge of the ribs, d_lid_rib inside the edge of the lid

    module rib_profile(x) {
        polygon([[x + w_lid_rib/2, -w_lid_rib/2], [x, 0], [x + w_lid_rib/2, w_lid_rib/2]]);
    }

    for (i = [0 : N_pot_rib - 1])
        rotate(pot_rib_angle(i)) hull() {
            translate([0, 0, z_lid_seat - epsilon]) linear_extrude(height = z_pot_rib - z_lid_seat + epsilon) rib_profile(x_tip);
            translate([0, 0, z_lid_seat + h_lid - epsilon]) linear_extrude(height = epsilon) rib_profile(r_pot_seat);
        }
}

// Placeholder of the push button for the assembly view, not printed
// Origin: center of the underside of the body, the pin rows lie across, along y
module button_model() {
    translate([-s_button/2, -s_button/2, 0]) cube([s_button, s_button, h_button_body]);
    cylinder(d = d_button_stem, h = h_button);
    for (x = [-1, 1], y = [-1, 1])
        translate([x*l_button_pins/2 - t_button_pin/2, y*w_button_pins/2 - 0.15, -l_button_pin])
            cube([t_button_pin, 0.3, l_button_pin + epsilon]);
}
