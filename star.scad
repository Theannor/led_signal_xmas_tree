// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Chubby star on a snow cap base, alternative to topper and snow cap
// Stands upright in the x-z plane, the front faces -y like the front branch
// Each point is the hull of a long center capsule and a short tip capsule along y
// Origin: center of the underside of the plug, sits in the recess of the top plate

include <defines.scad>
include <snowcap.scad>

fn_star = 48;           // Segments of the capsule spheres

// Cylinder along y with hemispherical ends, d = diameter, l = length of the cylinder part
module star_capsule(d, l) {
    hull() for (s = [-1, 1]) translate([0, s*l/2, 0]) sphere(d = d, $fn = fn_star);
}

// Star around its center, one point straight up
module star_body() {
    r_tip = d_star/2 - d_star_tip/2;
    for (i = [0 : 4]) let (a = 90 + i*72) hull() {
        star_capsule(d_star_core, l_star_core);
        translate([r_tip*cos(a), 0, r_tip*sin(a)]) star_capsule(d_star_tip, l_star_tip);
    }
}

module star_in_tree_frame() {
    translate([0, 0, z_tree_top + h_star_center]) star_body();
}

// In the installed position, like the snow cap
module star() {
    snowcap() star_in_tree_frame();
}

// Print position: upright on the flattened snow tongues like the snow cap
module star_print() {
    snowcap_print() star_in_tree_frame();
}
