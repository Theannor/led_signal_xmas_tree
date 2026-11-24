// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Snow cap: flat, smoothly rounded snow pile, alternative to the topper
// Drapes over the top of the tree, further down in the valleys than along the branches
// Origin: center of the underside of the plug, sits in the recess of the top plate

include <defines.scad>
include <tree.scad>

fn_snow = 24;           // Segments of the rounding sphere
fn_snow_fillet = 48;    // Segments of the fillets for the outer snow surface, keeps minkowski() fast

// Horizontal slab from depth d below the top face of the tree up to the top face
module snow_slab(d) {
    translate([-d_tree, -d_tree, z_tree_top - d]) cube([2*d_tree, 2*d_tree, d]);
}

// Top of one branch including light channel, convex
module snow_branch_top(d) {
    hull() intersection() {
        rotate(fillet_alpha) y_slab(y_leg_out) light_channel_outer();
        snow_slab(d);
    }
}

// Lower edge of the snow in a valley: d_valley deep at the center, rising in a curve to d_ridge at the branches
module snow_valley_drape(d_ridge, d_valley) {
    // Half width of the valley between the tangent points of the fillet at the lower edge
    x_t = x_fillet_top + (x_fillet_bottom - x_fillet_top)*d_valley/(z_tree_top - z_tree_bottom + 2);
    y_edge = x_t*sin(fillet_alpha) - y_leg_out*cos(fillet_alpha);
    n = fn_snow;
    rotate([90, 0, 90]) linear_extrude(height = d_tree) polygon(concat(
        [[-d_tree, z_tree_top], [d_tree, z_tree_top], [d_tree, z_tree_top - d_ridge]],
        [for (i = [0 : n]) let (y = y_edge*(1 - 2*i/n))
            [y, z_tree_top - d_ridge - (d_valley - d_ridge)*pow(cos(90*y/y_edge), 2)]],
        [[-d_tree, z_tree_top - d_ridge]]
    ));
}

// Area between two branches up to the fillet, without the branches
module snow_valley() {
    difference() {
        fillet_sector();
        fillet_cone(0, fn_snow_fillet);
        for (s = [-1, 1]) rotate(s*fillet_alpha)
            translate([0, -y_leg_out, z_tree_bottom - 2]) cube([d_tree, 2*y_leg_out, z_tree_top]);
    }
}

// Top of the area between two branches
module snow_valley_top(d_ridge, d_valley) {
    intersection() {
        snow_valley();
        snow_valley_drape(d_ridge, d_valley);
    }
}

// Flat dome on the top face, the upper half of an ellipsoid
module snow_dome_core() {
    h_core = h_snow - a_snow_thick;
    intersection() {
        translate([0, 0, z_tree_top]) scale([1, 1, h_core/r_topper]) sphere(r = r_topper, $fn = 2*fn_snow);
        translate([0, 0, h_core + 1]) snow_slab(h_core + 1);
    }
}

// Rounds a shape by the thickness of the snow layer
module snow_round() {
    minkowski() {
        children();
        sphere(r = a_snow_thick, $fn = fn_snow);
    }
}

// Along the branches one convex piece each, spanned from the dome down to the lower edge,
// so dome and overhang run into each other without a kink.
// In the valleys the snow follows the fillet, the edge of the dome continues it upward.
module snow_body() {
    for (i = [0 : N_corners - 1]) rotate(i*360/N_corners) {
        snow_round() hull() {
            snow_dome_core();
            snow_branch_top(h_snow_ridge);
            // Top of the valleys right next to the branch, otherwise their thin tips show as bumps
            intersection() {
                union() {
                    snow_valley();
                    rotate(2*fillet_alpha) snow_valley();
                }
                rotate(fillet_alpha) translate([0, -(y_leg_out + a_snow_thick), z_tree_top - 0.05])
                    cube([d_tree, 2*(y_leg_out + a_snow_thick), 0.05]);
            }
        }
        snow_round() snow_valley_top(h_snow_ridge, h_snow_valley);
    }
}

// Space taken by the tree, grown by the clearance
module snow_cavity() {
    intersection() {
        union() {
            tree_envelope_branches(a_snow_gap);
            // The grown valleys would protrude as spikes beyond the tangent points of the fillets
            intersection() {
                tree_envelope_valleys(a_snow_gap);
                hull() for (x_t = [x_fillet_top, x_fillet_bottom])
                    translate([0, 0, x_t == x_fillet_top ? z_tree_top + 1 : z_tree_bottom - 1])
                        cylinder(r = sqrt(pow(x_t, 2) + pow(y_leg_out, 2)) + a_snow_gap, h = epsilon, $fn = fn_fillet);
            }
            // Fills the slots of the LED strips between the branches
            translate([0, 0, z_tree_bottom]) linear_extrude(height = z_tree_top - z_tree_bottom)
                tree_plate_outline();
        }
        snow_slab(z_tree_top);
    }
}

// In the installed position, rotated with the tree like the topper
// Optional children are added in the unrotated tree frame (z = z_tree_top at the top face)
// before the cavity is cut, e.g. the star
module snowcap() {
    translate([0, 0, -(z_tree_top - h_topper_recess)]) rotate(a_tree_rot) {
        difference() {
            union() {
                snow_body();
                rotate(-a_tree_rot) children();
            }
            // render() keeps the preview below the CSG limit for many corners
            render(convexity = 10) snow_cavity();
        }
        // Plug in the recess of the top plate
        translate([0, 0, z_tree_top - h_topper_recess]) linear_extrude(height = h_topper_recess + epsilon)
            offset(delta = -a_topper_inset) tree_plate_outline();
    }
}

// Print position for now: upright, the tongues of snow in the valleys are cut flat and stand on the bed
// Printability is still open
module snowcap_print() {
    z_low = h_snow_valley + a_snow_thick*0.75 - h_topper_recess;
    intersection() {
        translate([0, 0, z_low]) snowcap() children();
        translate([-d_tree, -d_tree, 0]) cube([2*d_tree, 2*d_tree, 2*d_tree]);
    }
}
