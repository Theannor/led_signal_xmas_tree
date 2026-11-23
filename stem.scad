// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// LED-Halter: hohle Säule mit rundem Stamm, wird von unten durch den Deckel gesteckt
// Ursprung: Höhe der Deckelunterseite ohne Absenkung, der Flansch liegt bei z_stem_bottom

include <defines.scad>

module stem() {
    z_lid_bottom = z_stem_bottom + h_stem_flange;

    difference() {
        union() {
            // Flansch als Anschlag und Klebefläche unter dem Deckel
            translate([0, 0, z_stem_bottom]) {
                cylinder(r1 = r_stem_flange - c_pot, r2 = r_stem_flange, h = c_pot, $fn = 96);
                translate([0, 0, c_pot])
                    cylinder(r = r_stem_flange, h = h_stem_flange - c_pot, $fn = 96);
            }

            // Passfeder über die Deckeldicke, zeigt nach -y
            translate([-w_stem_key/2, -r_trunk - d_stem_key, z_lid_bottom - epsilon])
                cube([w_stem_key, d_stem_key + 1, h_lid + epsilon]);

            // Säule
            translate([0, 0, z_stem_bottom]) rotate(a_tree_rot)
                cylinder(r = r_column, h = z_top - z_stem_bottom, $fn = N_corners);
            // Runder Stamm bis zu den Kabelschlitzen
            translate([0, 0, z_stem_bottom])
                cylinder(r = r_trunk, h = z_trunk_top - z_stem_bottom, $fn = 96);
        }

        rotate(a_tree_rot) {
            // Innenraum durch Flansch und Säule
            translate([0, 0, z_stem_bottom - epsilon])
                cylinder(r = r_column_bore, h = z_top - z_stem_bottom + 2*epsilon, $fn = N_corners);

            cable_slots();

            // Von oben offene Nuten im Stamm, sie zentrieren den Baum
            for (i = [0 : N_corners - 1])
                rotate(180/N_corners + i*360/N_corners)
                    translate([x_tree_in - a_trunk_gap, -y_leg_out - a_trunk_gap, z_tree_bottom - 0.3])
                        cube([r_trunk - x_tree_in + a_trunk_gap + 1,
                              2*(y_leg_out + a_trunk_gap),
                              z_trunk_top - z_tree_bottom + 1.3]);
        }
    }
}

// Je Seitenfläche ein Schlitz unter und eine offene Kerbe über dem LED-Bereich
module cable_slots() {
    a_face = r_column * cos(180/N_corners);     // Abstand der Seitenfläche zur Mitte

    for (i = [0 : N_corners - 1])
        rotate([0, 0, 180/N_corners + i*360/N_corners])
            for (slot = [[z_led - h_cable_slot, h_cable_slot], [z_led_top, z_top - z_led_top + epsilon]])
                translate([a_face - a_wall_thin - epsilon, -w_cable_slot/2, slot[0]])
                    cube([a_wall_thin + 1, w_cable_slot, slot[1]]);
}

// Druckposition: Flansch auf dem Bett
module stem_print() {
    translate([0, 0, -z_stem_bottom]) stem();
}
