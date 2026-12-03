// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Flower pot for the ESP32 D1 mini with seat and snap-fit noses for the lid
// Origin: center of the underside, USB side points toward +y

include <defines.scad>
use <fonts/Space_Mono/SpaceMono-Bold.ttf>
use <fonts/Pathway_Gothic_One/PathwayGothicOne-Regular.ttf>

module box() {
    y_press_hole = y_usb_inner - l_esp + d_press_hole/2;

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
            esp_holder();
            version_text();

            // Snap-fit noses for the lid
            for (s = [-1, 1])
                translate([0, s*r_pot_seat, z_lid_seat + h_lid/2])
                    rotate([0, 90, 0]) cylinder(d = d_lid_nose, h = l_lid_nose, center = true);
        }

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

        // Logo on the underside
        rotate([0, 0, 180]) mirror([1, 0, 0]) translate([0, -d_pot_bottom/6, -epsilon])
            linear_extrude(height = a_logo_depth + epsilon)
                text(txt_logo, font = "Space Mono:style=Bold", size = h_logo, valign = "center", halign = "center");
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
            text(txt_version, font = "Pathway Gothic One:style=Regular", size = h_version, valign = "center", halign = "center");
}

// Holder for the board, the USB edge rests against the inner wall of the niche
module esp_holder() {
    h = h_esp_air + h_esp + h_usb/2;
    l = l_esp_holder;

    translate([0, y_usb_inner - l/2 + epsilon, a_wall_thick + h/2 - epsilon])
    difference() {
        union() {
            difference() {
                cube([w_esp_holder, l, h], center = true);
                // Space below the board
                translate([0, a_wall_thick/2 + epsilon, 0])
                    cube([w_esp - a_esp_overlap, l_esp, h + epsilon], center = true);
                // Space for the board and above it
                translate([0, a_wall_thick/2 + epsilon, h - h_usb/2 - h_esp])
                    cube([w_esp, l_esp, h + epsilon], center = true);
            }
            // Clamp for the board
            for (i = [0:3])
                translate([0, -l_esp/2 + a_wall_thick/2, h/2 - h_usb/2 + a_esp_clamp/2 + i*a_esp_clamp/2])
                    rotate([0, 90, 0]) cylinder(d = a_esp_clamp, h = w_esp, center = true);
        }
        // Remove the center section, only the corner pieces remain
        cube([w_esp - 2*l_esp_clamp, l + epsilon, h + epsilon], center = true);
    }
}
