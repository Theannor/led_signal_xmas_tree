// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Deckel als Blumenerde mit Mittelloch für den LED-Halter
// Ursprung: Mitte der Deckelunterseite

include <defines.scad>
include <box.scad>

module lid() {
    difference() {
        union() {
            // Platte mit Fase unten als Einführhilfe
            cylinder(d1 = d_lid - 2*c_pot, d2 = d_lid, h = c_pot, $fn = fn_pot);
            translate([0, 0, c_pot]) cylinder(d = d_lid, h = h_lid - c_pot, $fn = fn_pot);
            soil();
        }

        // Mittelloch für den Stamm
        translate([0, 0, -epsilon]) cylinder(r = r_lid_hole, h = h_lid + 2*epsilon, $fn = 96);

        // Kerbe für die Passfeder, legt die Drehlage des Halters fest
        translate([-w_stem_key/2 - a_stem_gap, -r_trunk - d_stem_key - a_stem_gap, -epsilon])
            cube([w_stem_key + 2*a_stem_gap, d_stem_key + a_stem_gap + 1, h_lid + 2*epsilon]);

        // Logo auf der Unterseite, neben dem Flansch
        rotate([0, 0, 180]) mirror([1, 0, 0]) translate([0, -y_logo_lid, -epsilon])
            linear_extrude(height = a_logo_depth + epsilon)
                text(txt_logo, font = "Space Mono:style=Bold", size = h_logo_lid, valign = "center", halign = "center");

        // Nuten für die Rastnasen
        for (s = [-1, 1])
            translate([0, s*d_lid/2, h_lid/2])
                rotate([0, 90, 0]) cylinder(d = d_lid_nose, h = l_lid_nose + 2*a_lid_nose_gap, center = true);
    }
}

// Krümel als Kegelstümpfe mit 45°-Flanken, drucken ohne Überhang
module soil() {
    r_in = r_trunk + d_stem_key + a_stem_gap + a_soil_margin + d_soil/2;
    r_out = d_lid/2 - a_soil_margin - d_soil/2;
    v = rands(0, 1, 4*N_soil, seed_soil);

    for (i = [0 : N_soil - 1]) {
        // Wurzel der Zufallszahl verteilt die Krümel gleichmäßig über die Ringfläche
        r = sqrt(pow(r_in, 2) + v[4*i]*(pow(r_out, 2) - pow(r_in, 2)));
        h = h_soil*(0.5 + 0.5*v[4*i + 2]);
        d = d_soil*(0.7 + 0.3*v[4*i + 3]);
        rotate(360*v[4*i + 1]) translate([r, 0, h_lid - epsilon]) rotate(60*v[4*i + 2])
            cylinder(d1 = d, d2 = d - 2*h, h = h + epsilon, $fn = 6);
    }
}
