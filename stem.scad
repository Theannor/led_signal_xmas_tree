// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// LED holder: hollow column with round trunk, inserted through the lid from above,
// a 45° cone at the trunk foot sits flush in the countersink of the lid and carries all downward forces,
// spring tongues below the lid hold it against pulling out, the visible part of the trunk carries a bark texture
// Origin: height of the underside of the lid without the drop, the lower end is at z_stem_bottom

include <defines.scad>
use <fonts/Space_Mono/SpaceMono-Bold.ttf>

module stem() {
    rotate(a_tree_rot) {
        slot_fillets();
        trunk_ribs();
    }
    stem_snap_noses();

    difference() {
        union() {
            // 45° cone at the trunk foot, sits flush in the countersink of the lid, 45° overhang when printed
            translate([0, 0, z_stem_cone])
                cylinder(r1 = r_trunk, r2 = r_stem_cone, h = a_stem_cone, $fn = 96);

            // Key across the lid thickness up into the cone, points toward -y
            translate([-w_stem_key/2, -r_trunk - d_stem_key, z_lid_bottom])
                cube([w_stem_key, d_stem_key + 1, z_lid_top - z_lid_bottom]);

            // Column
            translate([0, 0, z_stem_bottom]) rotate(a_tree_rot)
                cylinder(r = r_column, h = z_column_top - z_stem_bottom, $fn = N_corners);
            // Round trunk up to the cable slots
            translate([0, 0, z_stem_bottom])
                cylinder(r = r_trunk, h = z_trunk_top - z_stem_bottom, $fn = 96);
        }

        bark();
        stem_snap_slits();
        stem_logo();

        rotate(a_tree_rot) {
            // Cavity through trunk and column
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

// Crush ribs in the middle of each trunk groove bottom, they press radially against the inner edge of the branch
// and are squeezed when the tree is pushed on. Triangular cross-section, 45° lead-in at the upper end.
module trunk_ribs() {
    x_face = x_tree_in - a_trunk_gap;           // Groove bottom, distance from the axis
    d = a_trunk_gap + d_trunk_rib;              // Protrusion beyond the groove bottom
    h = z_trunk_top - z_tree_bottom;            // Height of the groove

    module rib_profile(p) {
        polygon([[x_face - w_trunk_rib/2, -w_trunk_rib/2], [x_face + p, 0], [x_face - w_trunk_rib/2, w_trunk_rib/2]]);
    }

    for (i = [0 : N_corners - 1])
        rotate(180/N_corners + i*360/N_corners) hull() {
            translate([0, 0, z_tree_bottom - epsilon]) linear_extrude(height = h - c_trunk_rib + epsilon) rib_profile(d);
            translate([0, 0, z_trunk_top - epsilon]) linear_extrude(height = epsilon) rib_profile(epsilon);
        }
}

// Angles of the spring tongues, offset from the key at -y
function stem_snap_angle(i) = -90 + 180/N_stem_snap + i*360/N_stem_snap;

// Cross-section of one nose in the r-z plane: 45° lead-in below, flat top face that catches the underside of the lid.
// The holder only comes out again when the tongues are pressed inward from below.
module stem_snap_profile() {
    polygon([
        [r_trunk - t_stem_snap/2, z_stem_snap_nose],
        [r_trunk, z_stem_snap_nose],
        [r_trunk + d_stem_snap, z_stem_snap_nose + d_stem_snap],
        [r_trunk + d_stem_snap, z_stem_snap_top],
        [r_trunk - t_stem_snap/2, z_stem_snap_top]
    ]);
}

// Slab of width w along +x, from z0 to z1
module stem_snap_slab(w, z0, z1) {
    translate([0, -w/2, z0]) cube([r_trunk + 1, w, z1 - z0]);
}

// Ring between the radii r0 and r1, from z0 to z1
module stem_snap_ring(r0, r1, z0, z1) {
    translate([0, 0, z0]) difference() {
        cylinder(r = r1, h = z1 - z0, $fn = 96);
        translate([0, 0, -1]) cylinder(r = r0, h = z1 - z0 + 2, $fn = 96);
    }
}

// U-shaped slits beside and above each tongue and a gap behind it, the tongue stays attached to the closed ring
// at the lower end of the trunk. The ceiling above the tongue is a short bridge inside the lid hole.
module stem_snap_slits() {
    s = a_stem_snap_slit;
    for (i = [0 : N_stem_snap - 1])
        rotate(stem_snap_angle(i))
            difference() {
                intersection() {
                    stem_snap_ring(r_trunk - t_stem_snap - s, r_trunk + s, z_stem_snap_root, z_stem_snap_top + s);
                    stem_snap_slab(w_stem_snap + 2*s, z_stem_snap_root - 1, z_stem_snap_top + s + 1);
                }
                // The tongue itself, its outer face slightly inside the trunk avoids coincident faces
                intersection() {
                    stem_snap_ring(r_trunk - t_stem_snap, r_trunk - epsilon, z_stem_snap_root - 1, z_stem_snap_top);
                    stem_snap_slab(w_stem_snap, z_stem_snap_root - 2, z_stem_snap_top + 1);
                }
            }
}

// Logo on the trunk below the lid, in the gap between the first two tongues at the back (+y side), upright.
// The text is extruded radially and cut to a shell, so the engraving has the same depth across the curved trunk.
module stem_logo() {
    intersection() {
        rotate(stem_snap_angle(0) + 180/N_stem_snap) translate([0, 0, z_logo_stem])
            rotate([90, 0, 90]) linear_extrude(height = r_trunk + 1)
                text(txt_logo, font = "Space Mono:style=Bold", size = h_logo_stem, valign = "center", halign = "center");
        stem_snap_ring(r_trunk - a_logo_depth_stem, r_trunk + 1, z_stem_bottom, z_lid_bottom);
    }
}

// Noses on the outside of the tongues
module stem_snap_noses() {
    for (i = [0 : N_stem_snap - 1])
        rotate(stem_snap_angle(i))
            intersection() {
                rotate_extrude($fn = 96) stem_snap_profile();
                stem_snap_slab(w_stem_snap, z_stem_snap_nose - 1, z_stem_snap_top + 1);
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

// Bark: irregular vertical furrows between the top of the lid and the tree, only cut inward.
// Each column around the trunk holds a random chain of lens-shaped furrows, the columns are
// offset against each other, so the furrows form a network with plates in between.
// Flat end at the lid top, 45° run-out below the tree, the groove bottoms stay intact.
module bark() {
    n_max = ceil((z_tree_bottom - z_lid_top) / (0.5*l_bark)) + 2;  // Upper bound of furrows per column

    intersection() {
        for (j = [0 : N_bark_columns - 1]) {
            v = rands(0, 1, 6*n_max + 1, seed_bark + j);
            l = [for (k = [0 : n_max - 1]) l_bark*(0.5 + 0.5*v[6*k])];
            gap = [for (k = [0 : n_max - 1]) -1.5 + 1.5*v[6*k + 1]];
            z0 = z_lid_top - l_bark*v[6*n_max];     // Random start below the lid top
            for (k = [0 : n_max - 1]) {
                z_start = z0 + sum_to(l, k) + sum_to(gap, k);
                if (z_start < z_tree_bottom)
                    rotate(360*(j + 0.8*(v[6*k + 2] - 0.5)) / N_bark_columns)
                        translate([0, 0, z_start + l[k]/2])
                            rotate([24*(v[6*k + 3] - 0.5), 0, 0])
                                bark_furrow(l[k], w_bark*(0.6 + 0.4*v[6*k + 4]), d_bark*(0.6 + 0.4*v[6*k + 5]));
            }
        }

        // Visible area, 45° run-out below the tree
        difference() {
            translate([0, 0, z_lid_top])
                cylinder(r = r_trunk + 2, h = z_tree_bottom - z_lid_top);
            translate([0, 0, z_tree_bottom - d_bark])
                cylinder(r1 = r_trunk - d_bark, r2 = r_trunk + epsilon, h = d_bark + epsilon, $fn = 96);
        }
    }
}

// One furrow along +x at z = 0: diamond-shaped opening of length l and width w on the surface,
// V-shaped cross-section with a ridge at depth d, the ends taper over 2 d (overhang well below 45°)
module bark_furrow(l, w, d) {
    e = 0.5;                                    // Extension beyond the surface for a clean cut
    lr = max(0, l - 4*d);                       // Length of the ridge
    x_out = r_trunk + e;
    z_tip = l/2 + (l - lr)/2 * e/d;             // Tips on the extension of the end tapers
    y_side = w/2 * (1 + e/d);                   // Sides on the extension of the V flanks
    hull()
        polyhedron(points = [
            [r_trunk - d, 0, -lr/2], [r_trunk - d, 0, lr/2],
            [x_out, 0, -z_tip], [x_out, 0, z_tip],
            [x_out, -y_side, 0], [x_out, y_side, 0]
        ], faces = [[0, 1, 2, 3, 4, 5]]);
}

// Sum of the first k elements of v
function sum_to(v, k) = k <= 0 ? 0 : v[k - 1] + sum_to(v, k - 1);

// Print position: lower end of the trunk on the bed
module stem_print() {
    translate([0, 0, -z_stem_bottom]) stem();
}
