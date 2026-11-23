// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Klassische Christbaumspitze: Fuß, Kugel und schlanke Spitze
// Ursprung: Mitte der ebenen Unterseite, sitzt in der Vertiefung der Deckplatte
// Druckt aufrecht ohne Stützen

include <defines.scad>
include <tree.scad>

r_topper_tip = 0.4;     // Radius der Kuppe
N_topper_steps = 24;    // Auflösung der Kurven im Profil

// Halbes Profil: x = Radius, y = Höhe
module topper_profile() {
    r_f = r_topper + 0.05;
    r_n = d_topper_neck/2;
    r_b = d_topper_ball/2;
    theta = acos(r_n/r_b);
    // Der 45°-Kegel vom Hals berührt die Kugel tangential bei -45°
    z_ball = h_topper_base + (r_b*cos(45) - r_n) + r_b*sin(45);
    z_ball_top = z_ball + r_b*sin(theta);
    n = N_topper_steps;

    polygon(concat(
        [[0, 0], [r_f, 0]],
        // Fuß, ab der Oberkante der Vertiefung konkav zum Hals
        [for (i = [0 : n]) let (t = i/n)
            [r_n + (r_f - r_n)*pow(1 - t, 2.5), h_topper_recess + (h_topper_base - h_topper_recess)*t]],
        // Kugel, beginnt am Ende des 45°-Kegels
        [for (i = [0 : n]) let (a = -45 + (theta + 45)*i/n)
            [r_b*cos(a), z_ball + r_b*sin(a)]],
        // Spitze, konkav auslaufend
        [for (i = [1 : n]) let (t = i/n)
            [r_topper_tip + (r_n - r_topper_tip)*pow(1 - t, 1.6), z_ball_top + h_topper_spike*t]],
        [[0, z_ball_top + h_topper_spike + r_topper_tip]]
    ));
}

module topper() {
    h_total = h_topper_base + d_topper_ball + h_topper_spike + 5;

    intersection() {
        rotate_extrude($fn = 64) topper_profile();
        union() {
            // Nur der Fuß folgt der Kontur der Vertiefung, die Kugel bleibt rund
            rotate(a_tree_rot) translate([0, 0, -1]) linear_extrude(height = h_topper_base + 1)
                offset(delta = -a_topper_inset) tree_plate_outline();
            translate([0, 0, h_topper_base - epsilon])
                cylinder(r = r_topper + d_topper_ball, h = h_total);
        }
    }
}

// Druckposition: aufrecht auf der ebenen Unterseite
module topper_print() {
    topper();
}
