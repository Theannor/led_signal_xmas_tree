// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Lid shaped as potting soil with a center hole and countersink for the LED holder
// Origin: center of the underside of the lid

include <defines.scad>
include <pot.scad>
include <stem.scad>

module lid() {
    difference() {
        union() {
            // Plate with a bottom chamfer as an insertion aid
            cylinder(d1 = d_lid - 2*c_pot, d2 = d_lid, h = c_pot, $fn = fn_pot);
            translate([0, 0, c_pot]) cylinder(d = d_lid, h = h_lid - c_pot, $fn = fn_pot);
            soil();
        }

        // Center hole for the trunk
        translate([0, 0, -epsilon]) cylinder(r = r_lid_hole, h = h_lid + 2*epsilon, $fn = 96);

        // Notch for the key, sets the rotational position of the holder
        translate([-w_stem_key/2 - a_stem_gap, -r_trunk - d_stem_key - a_stem_gap, -epsilon])
            cube([w_stem_key + 2*a_stem_gap, d_stem_key + a_stem_gap + 1, h_lid + 2*epsilon]);

        // 45° countersink for the cone of the LED holder, carries it against forces from above
        translate([0, 0, h_lid - a_stem_cone])
            cylinder(r1 = r_lid_hole, r2 = r_stem_cone + a_stem_gap + epsilon, h = a_stem_cone + epsilon, $fn = 96);

        // Logo on the underside, next to the center hole, at the front, away from the push button at the back
        mirror([1, 0, 0]) translate([0, -y_logo_lid, -epsilon])
            linear_extrude(height = a_logo_depth + epsilon)
                text(txt_logo, font = "Space Mono:style=Bold", size = h_logo_lid, valign = "center", halign = "center");

        // Hole for the stem of the push button and recess for its body from below, a short bridge
        // The 45° lead-in centers the button, which is only held by the lid across the rib
        button_place() {
            translate([0, 0, -epsilon]) cylinder(r = r_button_hole, h = h_lid + h_soil + 2*epsilon);
            hull() {
                translate([-x_button_recess, -x_button_recess, -epsilon])
                    cube([2*x_button_recess, 2*x_button_recess, epsilon]);
                translate([-x_button_pocket, -x_button_pocket, -epsilon])
                    cube([2*x_button_pocket, 2*x_button_pocket, h_button_recess + epsilon]);
            }
        }

        // Notch for the key rib of the pot, the lid fits in one position only
        rotate(a_lid_key) translate([r_pot_seat - d_lid_key - a_lid_key_gap, -w_lid_key/2 - a_lid_key_gap, -epsilon])
            cube([d_lid_key + a_lid_key_gap + 1, w_lid_key + 2*a_lid_key_gap, h_lid + h_soil + 2*epsilon]);

        // Grooves for the snap-fit noses
        for (s = [-1, 1])
            translate([0, s*d_lid/2, h_lid/2])
                rotate([0, 90, 0]) cylinder(d = d_lid_nose, h = l_lid_nose + 2*a_lid_nose_gap, center = true);
    }
}

// Crumbs as truncated cones with 45° flanks, print without overhang
module soil() {
    r_in = r_stem_cone + a_stem_gap + a_soil_margin + d_soil/2;
    r_out = d_lid/2 - a_soil_margin - d_soil/2;
    r_free = r_button_hole + a_soil_margin + d_soil/2;    // No crumbs around the stem of the push button
    v = rands(0, 1, 4*N_soil, seed_soil);

    for (i = [0 : N_soil - 1]) {
        // The square root of the random number spreads the crumbs evenly over the ring area
        r = sqrt(pow(r_in, 2) + v[4*i]*(pow(r_out, 2) - pow(r_in, 2)));
        a = 360*v[4*i + 1];
        h = h_soil*(0.5 + 0.5*v[4*i + 2]);
        d = d_soil*(0.7 + 0.3*v[4*i + 3]);
        if (norm(button_local(r*[cos(a), sin(a)])) > r_free)
            rotate(a) translate([r, 0, h_lid - epsilon]) rotate(60*v[4*i + 2])
                cylinder(d1 = d, d2 = d - 2*h, h = h + epsilon, $fn = 6);
    }
}
