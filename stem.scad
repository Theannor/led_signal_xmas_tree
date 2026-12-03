// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// LED holder: hollow column with round trunk, inserted through the lid from below
// Origin: height of the underside of the lid without the drop, the flange is at z_stem_bottom

include <defines.scad>

module stem() {
    z_lid_bottom = z_stem_bottom + h_stem_flange;

    rotate(a_tree_rot) slot_fillets();

    difference() {
        union() {
            // Flange as a stop and gluing surface below the lid
            translate([0, 0, z_stem_bottom]) {
                cylinder(r1 = r_stem_flange - c_pot, r2 = r_stem_flange, h = c_pot, $fn = 96);
                translate([0, 0, c_pot])
                    cylinder(r = r_stem_flange, h = h_stem_flange - c_pot, $fn = 96);
            }

            // Key across the lid thickness, points toward -y
            translate([-w_stem_key/2, -r_trunk - d_stem_key, z_lid_bottom - epsilon])
                cube([w_stem_key, d_stem_key + 1, h_lid + epsilon]);

            // Column
            translate([0, 0, z_stem_bottom]) rotate(a_tree_rot)
                cylinder(r = r_column, h = z_column_top - z_stem_bottom, $fn = N_corners);
            // Round trunk up to the cable slots
            translate([0, 0, z_stem_bottom])
                cylinder(r = r_trunk, h = z_trunk_top - z_stem_bottom, $fn = 96);
        }

        rotate(a_tree_rot) {
            // Cavity through flange and column
            translate([0, 0, z_stem_bottom - epsilon])
                cylinder(r = r_column_bore, h = z_column_top - z_stem_bottom + 2*epsilon, $fn = N_corners);

            cable_slots();

            // Grooves in the trunk, open at the top, which center and carry the tree
            for (i = [0 : N_corners - 1])
                rotate(180/N_corners + i*360/N_corners)
                    translate([x_tree_in - a_trunk_gap, -y_leg_out - a_trunk_gap, z_tree_bottom])
                        cube([r_trunk - x_tree_in + a_trunk_gap + 1,
                              2*(y_leg_out + a_trunk_gap),
                              z_trunk_top - z_tree_bottom + 1]);
        }
    }
}

// Per side face, one slot at a distance below and one open notch above the LED area
module cable_slots() {
    a_face = r_column * cos(180/N_corners);     // Distance of the side face from the center

    for (i = [0 : N_corners - 1])
        rotate([0, 0, 180/N_corners + i*360/N_corners])
            for (slot = [[z_trunk_top, h_cable_slot], [z_led_top, z_column_top - z_led_top + epsilon]])
                translate([a_face - a_wall_thin - epsilon, -w_cable_slot/2, slot[0]])
                    cube([a_wall_thin + 1, w_cable_slot, slot[1]]);
}

// Vertical fillets in the inner corners of the column at the height of the lower cable slots,
// reinforce the thin webs between the slots, taper off at 45° above and below
module slot_fillets() {
    z_mid = z_trunk_top + h_cable_slot/2;       // Center of the slots
    d_center = r_slot_fillet / sin(a_bore_corner/2);    // Distance of the arc center from the corner
    t_max = l_slot_fillet * cos(a_bore_corner/2);       // Depth of the tangent points along the bisector
    w = 2*l_slot_fillet;                                // Wide enough in y for the taper body

    for (i = [0 : N_corners - 1])
        rotate(i*360/N_corners)
            intersection() {
                // Fillet cross-section, corner along +x
                translate([0, 0, z_mid - h_slot_fillet/2 - t_max])
                    linear_extrude(height = h_slot_fillet + 2*t_max)
                        difference() {
                            polygon([
                                [r_column_bore + a_wall_thin/2, 0],
                                for (s = [-1, 1]) r_column_bore*[1, 0] + l_slot_fillet*[cos(180 + s*a_bore_corner/2), sin(180 + s*a_bore_corner/2)]
                            ]);
                            translate([r_column_bore - d_center, 0])
                                circle(r = r_slot_fillet, $fn = fn_fillet);
                        }
                // 45° taper above and below the full height
                hull() {
                    translate([r_column_bore - t_max, -w, z_mid - h_slot_fillet/2])
                        cube([t_max + a_wall_thin, 2*w, h_slot_fillet]);
                    translate([r_column_bore, -w, z_mid - h_slot_fillet/2 - t_max])
                        cube([a_wall_thin, 2*w, h_slot_fillet + 2*t_max]);
                }
            }
}

// Print position: flange on the bed
module stem_print() {
    translate([0, 0, -z_stem_bottom]) stem();
}
