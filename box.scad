// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Blumentopf für den ESP32 D1 mini mit Sitz und Rastnasen für den Deckel
// Ursprung: Mitte der Unterseite, USB-Seite zeigt nach +y

include <defines.scad>
use <fonts/Space_Mono/SpaceMono-Bold.ttf>

module box() {
    y_press_hole = y_usb_inner - l_esp + d_press_hole/2;

    difference() {
        union() {
            difference() {
                pot_outer();
                pot_cavity();
            }
            // Material um die USB-Nische
            intersection() {
                pot_outer();
                usb_shape(d_usb_plug + 2*a_wall_thick, y_usb_inner, true);
            }
            esp_holder();

            // Rastnasen für den Deckel
            for (s = [-1, 1])
                translate([0, s*r_pot_seat, z_lid_seat + h_lid/2])
                    rotate([0, 90, 0]) cylinder(d = d_lid_nose, h = l_lid_nose, center = true);
        }

        // Nische für den USB-Stecker von außen
        usb_shape(d_usb_plug, y_usb_face);

        // USB-Öffnung
        translate([0, (y_usb_inner + y_usb_face)/2, z_usb]) rotate([90, 0, 0])
            linear_extrude(height = a_usb_wall + 2*epsilon, center = true)
                usb_profile(h_usb);

        // Drückloch mit Fase
        translate([0, y_press_hole, -epsilon]) {
            cylinder(d = d_press_hole, h = a_wall_thick + 2*epsilon);
            cylinder(d1 = d_press_hole + 2*c_pot, d2 = d_press_hole, h = c_pot);
        }

        // Logo auf der Unterseite
        rotate([0, 0, 180]) mirror([1, 0, 0]) translate([0, -d_pot_bottom/6, -epsilon])
            linear_extrude(height = a_logo_depth + epsilon)
                text(txt_logo, font = "Space Mono:style=Bold", size = h_logo, valign = "center", halign = "center");
    }
}

// Außenform: Kegel, 45°-Ansatz und Rand, Fasen oben und unten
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

// Innenraum: folgt dem Kegel, oben der Sitz für den Deckel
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

// Langloch in der xy-Ebene, Gesamthöhe d, Mitte im Ursprung
module usb_profile(d) {
    hull()
        for (x = [-1, 1])
            translate([x*(w_usb - h_usb)/2, 0]) circle(d = d);
}

// Dünne Scheibe des Steckerprofils bei y, optional bis zur Unterseite verlängert
module usb_slice(d, y, dz = 0, to_floor = false) {
    translate([0, y, z_usb + dz]) rotate([90, 0, 0])
        linear_extrude(height = epsilon, center = true) {
            usb_profile(d);
            if (to_floor)
                translate([-(w_usb - h_usb + d)/2, -z_usb])
                    square([w_usb - h_usb + d, z_usb]);
        }
}

// Vertikale Rückwand bei y_back, nach außen waagerechter Boden und Decke mit 45°
module usb_shape(d, y_back, to_floor = false) {
    y_out = r_pot_rim + 1;
    hull() {
        usb_slice(d, y_back, 0, to_floor);
        usb_slice(d, y_out, 0, to_floor);
        usb_slice(d, y_out, y_out - y_back, to_floor);
    }
}

// Halter für die Platine, die USB-Kante liegt an der Innenwand der Nische
module esp_holder() {
    h = h_esp_air + h_esp + h_usb/2;
    l = l_esp_holder;

    translate([0, y_usb_inner - l/2 + epsilon, a_wall_thick + h/2 - epsilon])
    difference() {
        union() {
            difference() {
                cube([w_esp_holder, l, h], center = true);
                // Raum unter der Platine
                translate([0, a_wall_thick/2 + epsilon, 0])
                    cube([w_esp - a_esp_overlap, l_esp, h + epsilon], center = true);
                // Raum für die Platine und darüber
                translate([0, a_wall_thick/2 + epsilon, h - h_usb/2 - h_esp])
                    cube([w_esp, l_esp, h + epsilon], center = true);
            }
            // Klemmung für die Platine
            for (i = [0:3])
                translate([0, -l_esp/2 + a_wall_thick/2, h/2 - h_usb/2 + a_esp_clamp/2 + i*a_esp_clamp/2])
                    rotate([0, 90, 0]) cylinder(d = a_esp_clamp, h = w_esp, center = true);
        }
        // Mittelteil entfernen, nur die Eckstücke bleiben
        cube([w_esp - 2*l_esp_clamp, l + epsilon, h + epsilon], center = true);
    }
}
