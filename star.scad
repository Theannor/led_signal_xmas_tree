// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Flat five-pointed star with a pin, plugged into the hole of the snow cap
// Stands upright in the x-z plane, the front faces -y like the front branch
// Origin: center of the underside of the plug of the snow cap

include <defines.scad>
include <snowcap.scad>

// Distance of the edges from the center, the same for all edges
star_edge_dx = d_star/2 - d_star_notch/2*cos(36);
star_edge_dy = d_star_notch/2*sin(36);
r_star_edge = d_star/2*star_edge_dy / sqrt(pow(star_edge_dx, 2) + pow(star_edge_dy, 2));
assert(r_star_tip < r_star_edge, "r_star_tip too large for the star");

// Corners of the outline after moving all edges inward by r_star_tip, one point toward +y
function star_corner(i) = let (a = 90 + i*36)
    ((i + 10) % 2 == 0 ? d_star : d_star_notch)/2 * (1 - r_star_tip/r_star_edge) * [cos(a), sin(a)];

// Rounds the tips and chamfers both sides at exactly 45°, also at the tips
module star_edge_tool() {
    cylinder(r = r_star_tip, h = h_star - 2*c_star, center = true, $fn = 32);
    for (m = [0, 1]) mirror([0, 0, m]) translate([0, 0, h_star/2 - c_star])
        cylinder(r1 = r_star_tip, r2 = r_star_tip - c_star, h = c_star, $fn = 32);
}

// Lying star around its center, front toward +z, one convex piece per point
module star_plate() {
    for (i = [0 : 2 : 8]) hull()
        for (p = [[0, 0], star_corner(i - 1), star_corner(i), star_corner(i + 1)])
            translate(p) star_edge_tool();
}

// Pin below the notch, in the installed orientation, z = 0 is the notch
// Reaches into the star, so that it is also connected at the chamfer of the back
module star_pin() {
    z_end = -l_star_pin_free - l_star_pin;
    hull() {
        translate([0, 0, z_end + c_star_pin])
            linear_extrude(height = -z_end - c_star_pin + 2.5*c_star) star_pin_profile();
        translate([0, 0, z_end]) linear_extrude(height = epsilon) star_pin_profile(-c_star_pin);
    }
}

// Lying star with the pin
module star_lying() {
    star_plate();
    translate([0, -d_star_notch/2, 0]) rotate([-90, 0, 0]) star_pin();
}

// In the installed position, upright with the pin in the snow cap
module star() {
    translate([0, 0, h_tip_recess + h_snow + l_star_pin_free + d_star_notch/2])
        rotate([90, 0, 0]) star_lying();
}

// Print position: lying on the back, the pin also lies on the bed
module star_print() {
    translate([0, 0, h_star/2]) star_lying();
}
