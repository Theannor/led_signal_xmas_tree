// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Green tree as a single printed part and translucent light channels
// Coordinates: origin at the center of the underside of the lid, before rotating by a_tree_rot
// light_channel(): branch points toward +x
// tree(): one column corner points toward +x, the branches are at 180/N_corners + i*360/N_corners

include <defines.scad>
use <fonts/Space_Mono/SpaceMono-Bold.ttf>

tier_overlap = 0.35;    // Fraction by which the tiers overlap
r_tree_tip = x_tree_in + a_wall_thick + 2;  // Radius of the silhouette at the top

// Tiers of the silhouette, counted from the bottom
h_tier = (z_tree_top - z_tree_bottom - 2*a_wall_thin) / (N_tiers - (N_tiers - 1)*tier_overlap);
// Each tier tapers upward to the top, which creates deep steps
function r_tier(i) = r_tree_tip + (d_tree/2 - a_wall_thin - r_tree_tip)*pow((N_tiers - i)/N_tiers, 0.8);
// The top face runs inward at no more than 45°, which also keeps the light channel ceiling printable
function r_tier_top(i) = max(r_tree_tip, r_tier(i) - (h_tier - 2*r_tree_round));

// Fillet: circle tangent to both legs, x_t = tangent point along the branch direction
fillet_alpha = 180/N_corners;
fillet_grow = 0.45;     // Fraction by which the fillet grows downward toward the branch tip
x_fillet_top = min((r_column + 0.3 + a_wall_thick - y_leg_out) / (1 - sin(fillet_alpha)) * cos(fillet_alpha),
                   r_tree_tip - 1);
x_fillet_bottom = x_fillet_top + fillet_grow*(d_tree/2 - a_wall_thin - x_fillet_top);
function fillet_center(x_t) = x_t / cos(fillet_alpha);
function fillet_radius(x_t) = fillet_center(x_t)*sin(fillet_alpha) - y_leg_out;
function fillet_chord(x_t) = x_t*cos(fillet_alpha) + y_leg_out*sin(fillet_alpha);

// Plug contour of the tip: top plate reduced by rim and clearance
x_fillet_plate = x_fillet_top + (x_fillet_bottom - x_fillet_top)/(z_tree_top - z_tree_bottom + 2);
a_tip_inset = a_wall_thick + a_tip_gap;

// Silhouette in the branch plane: x = distance from the axis, y = height
module tree_silhouette() {
    $fn = 24;
    z_min = z_tree_bottom + a_wall_thin;

    // Round the valleys
    offset(r = -r_tree_round) offset(delta = r_tree_round)
    union() {
        for (i = [0 : N_tiers - 1]) {
            z_b = z_min + i*h_tier*(1 - tier_overlap);
            r_b = r_tier(i);
            x_c = r_b - r_tree_round;
            z_c = z_b + r_tree_round;
            // Contact point of the 45° underside on the rounded branch tip
            x_45 = x_c + r_tree_round*cos(45);
            z_45 = z_c - r_tree_round*sin(45);
            r_t = r_tier_top(i);

            // The 45° face is cut off below the bottom edge of the tree
            intersection() {
                hull() {
                    translate([x_c, z_c]) circle(r = r_tree_round);
                    translate([r_t - r_tree_round, z_b + h_tier - r_tree_round]) circle(r = r_tree_round);
                    translate([-20, z_b]) square([1, h_tier]);
                    // Higher tiers: the underside runs inward and downward at 45°
                    if (i > 0) translate([-19, z_45 - (x_45 + 19)]) square(epsilon);
                }
                translate([-30, z_min]) square([d_tree + 30, 2*z_tree_top]);
            }
        }
    }
}

// Outer contour of the light channel including the cap
module light_channel_outer() {
    intersection() {
        offset(r = a_wall_thin, $fn = 24) tree_silhouette();
        translate([x_tree_in, 0]) square([d_tree, 2*z_tree_top]);
    }
}

// Extrude a 2D profile symmetrically along the y axis
module y_slab(y_half) {
    rotate([90, 0, 0]) linear_extrude(height = 2*y_half, center = true) children();
}

// U-profile, open toward the column, with a flush cap
module light_channel() {
    x_cap = x_tree_in + a_wall_thick + a_channel_gap;  // Cap starts behind the webs
    z_cut = z_top - a_channel_gap;                     // Bottom edge of the cutout for the top plate
    dx = x_cap - x_tree_in + 1;

    difference() {
        union() {
            y_slab(y_light_outer) light_channel_outer();
            light_snap_ridges();
            // Cap around the silhouette
            y_slab(y_leg_out) difference() {
                light_channel_outer();
                tree_silhouette();
                square([x_cap, 2*z_tree_top]);
            }
        }

        // Cavity, a thin wall remains at the bottom
        y_slab(y_light_inner) intersection() {
            tree_silhouette();
            translate([-d_tree, z_channel_bottom + a_wall_thin]) square([3*d_tree, 2*z_tree_top]);
        }

        // Cutout for the top plate with a 45° slope
        y_slab(y_leg_out + 1)
            polygon([[x_cap - dx, z_cut - dx], [x_cap, z_cut], [x_cap, z_tree_top + 1], [x_cap - dx, z_tree_top + 1]]);

        // Flush on the tree floor at the bottom
        translate([0, -y_leg_out - 1, z_tree_bottom - 1])
            cube([d_tree, 2*(y_leg_out + 1), z_channel_bottom - z_tree_bottom + 1]);
    }
}

// Cross-section of the snap ridge on the -y side wall of a light channel in the x-y plane, with 45° faces.
// p is the protrusion beyond the side wall, enlarged by gap it is the groove in the leg.
module light_snap_profile(p, gap = 0) {
    x0 = x_light_snap - w_light_snap_flat/2;
    x1 = x_light_snap + w_light_snap_flat/2;
    offset(delta = gap) polygon([
        [x0 - p, -y_light_outer + a_wall_thin/2], [x0 - p, -y_light_outer], [x0, -y_light_outer - p],
        [x1, -y_light_outer - p], [x1 + p, -y_light_outer], [x1 + p, -y_light_outer + a_wall_thin/2]
    ]);
}

// Ridges on both side walls of a light channel, 45° taper at the lower end
module light_snap_ridges() {
    for (m = [0, 1]) mirror([0, m, 0]) hull() {
        translate([0, 0, z_light_snap_bottom]) linear_extrude(height = epsilon) light_snap_profile(epsilon);
        translate([0, 0, z_light_snap_bottom + d_light_snap])
            linear_extrude(height = z_light_snap_top - z_light_snap_bottom - d_light_snap) light_snap_profile(d_light_snap);
    }
}

// Grooves in both legs of a branch, open toward the tree floor, 45° taper at the upper end
module light_snap_grooves() {
    d = d_light_snap + a_channel_gap;
    z1 = z_light_snap_top + a_channel_gap;
    for (m = [0, 1]) mirror([0, m, 0]) hull() {
        translate([0, 0, z_tree_floor - epsilon]) linear_extrude(height = z1 - z_tree_floor + epsilon)
            light_snap_profile(d_light_snap, a_channel_gap);
        translate([0, 0, z1 + d]) linear_extrude(height = epsilon) light_snap_profile(epsilon, a_channel_gap);
    }
}

// One leg in the branch plane, on the -y side of the branch
module tree_leg() {
    y_mid = (y_leg_in + y_leg_out)/2;

    translate([0, -y_mid, 0]) y_slab((y_leg_out - y_leg_in)/2)
        intersection() {
            offset(delta = -a_channel_gap) tree_silhouette();
            translate([x_tree_in, 0]) square([d_tree, 2*z_tree_top]);
        }
}

// Oblique fillet cone, small at the top and large at the bottom, dr increases the radius
module fillet_cone(dr = 0, fn = fn_fillet) {
    $fn = fn;
    hull() {
        translate([fillet_center(x_fillet_top), 0, z_tree_top + 1])
            cylinder(r = fillet_radius(x_fillet_top) + dr, h = epsilon);
        translate([fillet_center(x_fillet_bottom), 0, z_tree_bottom - 1])
            cylinder(r = fillet_radius(x_fillet_bottom) + dr, h = epsilon);
    }
}

// Clearance for column and LED strips over the full height
module tree_clearance() {
    translate([0, 0, z_tree_bottom - 2]) linear_extrude(height = z_tree_top - z_tree_bottom + 4)
        union() {
            offset(delta = 0.3) circle(r = r_column, $fn = N_corners);
            for (i = [0 : N_corners - 1])
                rotate(fillet_alpha + i*360/N_corners)
                    translate([a_column - 1, -w_led/2 - 0.1]) square([h_strip + a_strip_gap + 1, w_led + 0.2]);
        }
}

// Area between the legs, on the column-facing side of the fillet circle
module fillet_sector() {
    intersection() {
        translate([0, 0, z_tree_bottom - 1]) linear_extrude(height = z_tree_top - z_tree_bottom + 2)
            intersection() {
                rotate(fillet_alpha) translate([-100, -100 - y_leg_in]) square([200, 100]);
                rotate(-fillet_alpha) translate([-100, y_leg_in]) square([200, 100]);
            }
        hull() {
            translate([-50, -50, z_tree_top + 1])
                cube([50 + fillet_chord(x_fillet_top), 100, epsilon]);
            translate([-50, -50, z_tree_bottom - 1])
                cube([50 + fillet_chord(x_fillet_bottom), 100, epsilon]);
        }
    }
}

// Filled outer hull of the tree: branches including light channels, grown by g
module tree_envelope_branches(g = 0) {
    for (i = [0 : N_corners - 1])
        rotate(fillet_alpha + i*360/N_corners) y_slab(y_leg_out + g)
            offset(delta = g) light_channel_outer();
}

// Filled outer hull of the tree: area between the branches up to the fillets, grown by g
module tree_envelope_valleys(g = 0, fn = fn_fillet) {
    for (i = [0 : N_corners - 1])
        rotate(i*360/N_corners) difference() {
            fillet_sector();
            fillet_cone(-g, fn);
        }
}

// Closed floor, tongues across the full branch width engage the trunk grooves
module tree_floor() {
    intersection() {
        translate([-d_tree, -d_tree, z_tree_bottom])
            cube([2*d_tree, 2*d_tree, z_tree_floor - z_tree_bottom]);
        union() {
            tree_envelope_branches();
            difference() {
                tree_envelope_valleys();
                translate([0, 0, z_tree_bottom - 1])
                    cylinder(r = r_trunk + a_trunk_gap, h = a_wall_thick + 2, $fn = 96);
            }
        }
    }
}

// Concave curved wall between the two legs, widening toward the bottom
module tree_fillet() {
    difference() {
        intersection() {
            difference() {
                fillet_cone(a_wall_thick);
                fillet_cone(0);
            }
            fillet_sector();
            // Trim at the silhouette of both branches
            rotate(fillet_alpha) y_slab(d_tree) offset(delta = -a_channel_gap) tree_silhouette();
            rotate(-fillet_alpha) y_slab(d_tree) offset(delta = -a_channel_gap) tree_silhouette();
        }
        tree_clearance();
    }
}

// Corner piece made of two legs and a fillet
module tree_corner() {
    alpha = 180/N_corners;
    rotate(alpha) tree_leg();
    mirror([0, 1, 0]) rotate(alpha) tree_leg();
    tree_fillet();
}

// Top plate, its corners follow the fillets
module tree_plate() {
    difference() {
        translate([0, 0, z_top]) linear_extrude(height = a_wall_thick)
            offset(delta = h_strip + a_wall_thick) circle(r = r_column, $fn = N_corners);
        for (i = [0 : N_corners - 1])
            rotate(i*360/N_corners) fillet_cone(0);
    }
}

// Contour of the top plate with the fillets
module tree_plate_outline() {
    difference() {
        offset(delta = h_strip + a_wall_thick) circle(r = r_column, $fn = N_corners);
        for (i = [0 : N_corners - 1])
            rotate(i*360/N_corners)
                translate([fillet_center(x_fillet_plate), 0])
                    circle(r = fillet_radius(x_fillet_plate), $fn = fn_fillet);
    }
}

// All corner pieces with a shared top plate, stands on the bottom of the trunk grooves
module tree() {
    difference() {
        union() {
            for (i = [0 : N_corners - 1])
                rotate(i*360/N_corners) tree_corner();
            tree_plate();
            tree_floor();
        }
        // Grooves for the snap ridges of the light channels
        for (i = [0 : N_corners - 1])
            rotate(fillet_alpha + i*360/N_corners) light_snap_grooves();

        // Opening for the plug of the tip through the top plate
        translate([0, 0, z_top - 1]) linear_extrude(height = a_wall_thick + 2)
            offset(delta = -a_wall_thick) tree_plate_outline();

        tree_logo();
    }
}

// Logo on the underside of the floor below the front branch (toward -y after a_tree_rot), close to the trunk.
// Runs along the branch and is mirrored, so it reads from the trunk outward when seen from below.
module tree_logo() {
    rotate(180/N_corners) translate([x_logo_tree, 0, z_tree_bottom - epsilon])
        mirror([0, 1, 0]) linear_extrude(height = a_logo_depth + epsilon)
            text(txt_logo, font = "Space Mono:style=Bold", size = h_logo_tree, valign = "center", halign = "center");
}

// Print position: upright, the flat underside stands on the print bed
module light_channel_print() {
    translate([0, 0, -z_channel_bottom]) light_channel();
}

module tree_print() {
    translate([0, 0, -z_tree_bottom]) tree();
}
