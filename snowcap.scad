// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Snow cap: flat rim around the top of the tree, smoothly rounded dome above, optionally with a hole for the star
// Outer surface: one polyhedron of rings with the same number of points, star-shaped around the axis
// Origin: center of the underside of plug and rim, the plug sits in the opening of the top plate

include <defines.scad>
include <tree.scad>

n_snow_rings = 32;      // Rings of the dome
n_snow_line = 8;        // Segments per straight piece of the contour
n_snow_corner = 6;      // Segments per rounded corner
n_snow_arc = 24;        // Segments per half fillet

// Reach of the cavity along a branch at the lower edge of the rim: rounded tip, below it the straight flank
// The clearance also grows the rounding and the depth below its apex
snow_r_round = r_tree_round + a_wall_thin + a_snow_gap;
snow_rim_d = h_snow_rim + a_snow_gap;
snow_flank_a = atan2(r_tier(N_tiers - 1) - r_tier_top(N_tiers - 1), h_tier - 2*r_tree_round);   // Inclination
snow_flank_d = snow_r_round*(1 - sin(snow_flank_a));    // Depth at which the flank starts
x_snow_branch = r_tier_top(N_tiers - 1) - r_tree_round + (snow_rim_d <= snow_flank_d
    ? sqrt(pow(snow_r_round, 2) - pow(snow_r_round - snow_rim_d, 2))
    : snow_r_round*cos(snow_flank_a) + (snow_rim_d - snow_flank_d)*tan(snow_flank_a));

// Contour of one half branch at the rim, branch toward +x, from the branch tip to the middle of the valley
a_snow_out = a_snow_gap + a_wall_thin;      // Distance of the outer surface from the tree
x_snow_fillet = x_fillet_top + (x_fillet_bottom - x_fillet_top)*(h_snow_rim + 1)/(z_tree_top - z_tree_bottom + 2);
snow_r_fillet = fillet_radius(x_snow_fillet) - a_snow_out;
assert(snow_r_fillet > 0, "Snow cap too thick for the fillets between the branches");
snow_corner = [max(x_snow_branch, x_snow_fillet), y_leg_out + a_snow_gap];
snow_half = concat(
    [for (i = [0 : n_snow_line - 1]) [snow_corner[0] + a_wall_thin, snow_corner[1]*i/n_snow_line]],
    [for (i = [0 : n_snow_corner]) snow_corner + a_wall_thin*[cos(90*i/n_snow_corner), sin(90*i/n_snow_corner)]],
    [for (i = [1 : n_snow_line - 1])
        [snow_corner[0] + (x_snow_fillet - snow_corner[0])*i/n_snow_line, y_leg_out + a_snow_out]],
    [for (i = [0 : n_snow_arc]) let (a = -90 - (90 - fillet_alpha)*i/n_snow_arc)
        [x_snow_fillet, fillet_center(x_snow_fillet)*sin(fillet_alpha)] + snow_r_fillet*[cos(a), sin(a)]]
);

// Whole contour as [angle, radius], counterclockwise, the mirrored half shares its end points
snow_polar = [for (p = snow_half) [atan2(p[1], p[0]), norm(p)]];
snow_contour = [for (i = [0 : N_corners - 1]) let (a = fillet_alpha + i*360/N_corners, n = len(snow_polar))
    each concat(
        [for (p = snow_polar) [a + p[0], p[1]]],
        [for (j = [n - 2 : -1 : 1]) [a + 2*fillet_alpha - snow_polar[j][0], snow_polar[j][1]]])];
r_snow_round = min([for (p = snow_polar) p[1]]);    // The contour only shrinks on its way into this circle

// Point of the dome, t = 0 at the top plate, t = 90 at the apex, z relative to the top plate
function snow_blend(t) = let (u = sin(t)) u*u*(3 - 2*u);
function snow_point(p, t) = let (r = cos(t)*(p[1] + (r_snow_round - p[1])*snow_blend(t)))
    [r*cos(p[0]), r*sin(p[0]), h_snow*sin(t)];

// Vertical rim, then the dome
module snow_body() {
    n = len(snow_contour);
    m = n_snow_rings;
    points = concat(
        [for (p = snow_contour) let (q = snow_point(p, 0)) [q[0], q[1], -h_snow_rim]],
        [for (k = [0 : m - 1], p = snow_contour) snow_point(p, 90*k/m)],
        [[0, 0, -h_snow_rim], [0, 0, h_snow]]);
    bottom = n*(m + 1);
    top = bottom + 1;
    translate([0, 0, z_tree_top]) polyhedron(points = points, convexity = 10, faces = [
        for (j = [0 : n - 1]) let (l = (j + 1) % n) each concat(
            [[bottom, j, l], [top, n*m + l, n*m + j]],
            [for (k = [0 : m - 1]) each [[n*k + j, n*(k + 1) + j, n*(k + 1) + l], [n*k + j, n*(k + 1) + l, n*k + l]]])
    ]);
}

// Horizontal slab from depth d below the top face of the tree up to the top face
module snow_slab(d) {
    translate([-d_tree, -d_tree, z_tree_top - d]) cube([2*d_tree, 2*d_tree, d]);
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
                // With few corners they would also reach past the tips of the branches
                intersection_for (i = [0 : N_corners - 1])
                    rotate(fillet_alpha + i*360/N_corners) y_slab(d_tree)
                        offset(delta = a_snow_gap + a_wall_thin) tree_silhouette();
            }
            // Fills the slots of the LED strips between the branches
            translate([0, 0, z_tree_bottom]) linear_extrude(height = z_tree_top - z_tree_bottom)
                tree_plate_outline();
        }
        // Reaches below the rim, so that the body is cut cleanly
        snow_slab(h_snow_rim + 1);
    }
}

// In the installed position, rotated with the tree
module snowcap() {
    translate([0, 0, -(z_tree_top - h_tip_recess)]) rotate(a_tree_rot) {
        difference() {
            snow_body();
            // render() keeps the preview below the CSG limit for many corners
            render(convexity = 10) snow_cavity();
        }
        // Plug in the opening of the top plate
        translate([0, 0, z_tree_top - h_tip_recess]) linear_extrude(height = h_tip_recess + epsilon)
            offset(delta = -a_tip_inset) tree_plate_outline();
        tip_ribs();
    }
}

// Crush ribs in the middle of each straight side of the plug, they are squeezed when the snow cap is pressed in.
// Triangular cross-section, the lead-in at the lower end rises at no more than 45°.
module tip_ribs() {
    x_face = a_column + h_strip - a_tip_gap;    // Side of the plug, distance from the axis
    d = a_tip_gap + d_tip_rib;                  // Protrusion beyond the side of the plug
    z0 = z_tree_top - h_tip_recess;

    module rib_profile(p) {
        polygon([[x_face - w_tip_rib/2, -w_tip_rib/2], [x_face + p, 0], [x_face - w_tip_rib/2, w_tip_rib/2]]);
    }

    for (i = [0 : N_corners - 1])
        rotate(fillet_alpha + i*360/N_corners) hull() {
            translate([0, 0, z0]) linear_extrude(height = epsilon) rib_profile(epsilon);
            translate([0, 0, z0 + c_tip_rib]) linear_extrude(height = h_tip_recess - c_tip_rib + epsilon) rib_profile(d);
        }
}

// Print position: upright, the flat rim and the plug stand on the bed
module snowcap_print(hole = false) {
    if (hole) snowcap_hole(); else snowcap();
}

// ============================================================================
// Hole for the star
// ============================================================================

// Lower edge of the star: straight from the notch down to the two lower tips
x_star_low = d_star/2*sin(36);
k_star_low = (d_star/2*cos(36) - d_star_notch/2) / x_star_low;

// Visible length of the pin, the lower edges of the star stay clear of the dome
// Takes all points of the dome below the star, 1 mm wider than the star is thick
l_star_pin_free = a_star_gap + max([for (p = snow_contour, k = [0 : n_snow_rings])
    let (q = snow_point([p[0] + a_tree_rot, p[1]], 90*k/n_snow_rings))
    abs(q[1]) <= h_star/2 + 1 && abs(q[0]) <= x_star_low ? k_star_low*abs(q[0]) - (h_snow - q[2]) : 0]);

// Rectangle as thick as the star with the same 45° chamfers, shared by the pin of the star and the hole, g = clearance
module star_pin_profile(g = 0) {
    x = w_star_pin/2;
    y = h_star/2;
    offset(delta = g) polygon([
        [x - c_star, -y], [x, -y + c_star], [x, y - c_star], [x - c_star, y],
        [-x + c_star, y], [-x, y - c_star], [-x, -y + c_star], [-x + c_star, -y]]);
}

// Snow cap with a centered hole for the star, in the installed position
module snowcap_hole() {
    difference() {
        snowcap();
        translate([0, 0, h_tip_recess + h_snow - l_star_pin - a_star_pin_gap])
            linear_extrude(height = l_star_pin + a_star_pin_gap + 1) star_pin_profile(a_star_pin_gap);
    }
}

// Print position like the snow cap
module snowcap_hole_print() {
    snowcap_print(hole = true);
}
