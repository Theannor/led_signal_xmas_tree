// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Flat five-pointed star, plugged onto the pin of the snow cap
// Stands upright in the x-z plane, the front faces -y like the front branch
// Origin: center of the underside of the plug of the snow cap

include <defines.scad>
include <snowcap.scad>

// Distance of the edges from the center, the same for all edges
star_edge_dx = d_star/2 - d_star_notch/2*cos(36);
star_edge_dy = d_star_notch/2*sin(36);
r_star_edge = d_star/2*star_edge_dy / sqrt(pow(star_edge_dx, 2) + pow(star_edge_dy, 2));
assert(c_star < r_star_edge, "c_star too large for the star");

// Outline, one point toward +y
module star_outline() {
    offset(r = r_star_tip) offset(delta = -r_star_tip)
        polygon([for (i = [0 : 9]) let (r = (i % 2 == 0 ? d_star : d_star_notch)/2, a = 90 + i*36)
            [r*cos(a), r*sin(a)]]);
}

// Lying star around its center, front toward +z, chamfered on both sides
// Scaling moves all edges inward by the same distance
module star_plate() {
    for (m = [0, 1]) mirror([0, 0, m]) {
        translate([0, 0, h_star/2 - c_star])
            linear_extrude(height = c_star, scale = 1 - c_star/r_star_edge) star_outline();
    }
    translate([0, 0, -h_star/2 + c_star])
        linear_extrude(height = h_star - 2*c_star) star_outline();
}

// Lying star with the hole for the pin, opens into the lower notch
module star_lying() {
    difference() {
        star_plate();
        translate([0, -d_star, 0]) rotate([-90, 0, 0])
            linear_extrude(height = d_star - d_star_notch/2 + l_star_pin + a_star_pin_gap)
                star_pin_profile(a_star_pin_gap);
    }
}

// In the installed position, upright on the pin
module star() {
    translate([0, 0, h_tip_recess + h_snow + l_star_pin_free + d_star_notch/2])
        rotate([90, 0, 0]) star_lying();
}

// Print position: lying on the back, the flat of the hole is at the top and printed as a short bridge
module star_print() {
    translate([0, 0, h_star/2]) star_lying();
}
