// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Grüner Baum als ein Druckteil und transluzente Lichtkanäle
// Koordinaten: Ursprung Mitte der Deckelunterseite, vor der Drehung um a_tree_rot
// light_channel(): Ast zeigt nach +x
// tree(): eine Säulenecke zeigt nach +x, die Äste liegen bei 180/N_corners + i*360/N_corners

include <defines.scad>

tier_overlap = 0.35;    // Anteil, um den sich die Ebenen überlappen
r_tree_tip = x_tree_in + a_wall_thick + 2;  // Radius der Silhouette an der Spitze

// Hohlkehle: Kreis tangential an beide Schenkel, x_t = Tangentenpunkt in Astrichtung
fillet_alpha = 180/N_corners;
fillet_grow = 0.45;     // Anteil, um den die Kehle nach unten in Richtung Astspitze wächst
x_fillet_top = min((r_column + 0.3 + a_wall_thick - y_leg_out) / (1 - sin(fillet_alpha)) * cos(fillet_alpha),
                   r_tree_tip - 1);
x_fillet_bottom = x_fillet_top + fillet_grow*(d_tree/2 - a_wall_thin - x_fillet_top);
function fillet_center(x_t) = x_t / cos(fillet_alpha);
function fillet_radius(x_t) = fillet_center(x_t)*sin(fillet_alpha) - y_leg_out;
function fillet_chord(x_t) = x_t*cos(fillet_alpha) + y_leg_out*sin(fillet_alpha);

// Kontur der Spitze: Deckplatte um Rand und Spiel verkleinert
x_fillet_plate = x_fillet_top + (x_fillet_bottom - x_fillet_top)/(z_tree_top - z_tree_bottom + 2);
a_topper_inset = a_wall_thin + a_topper_gap;
x_topper_face = a_column + h_strip + a_wall_thick - a_topper_inset;
y_topper_corner = fillet_center(x_fillet_plate)*sin(fillet_alpha)
    - sqrt(pow(fillet_radius(x_fillet_plate) + a_topper_inset, 2) - pow(x_topper_face - x_fillet_plate, 2));
r_topper = sqrt(pow(x_topper_face, 2) + pow(y_topper_corner, 2));   // größter Radius des Fußes

// Silhouette in der Astebene: x = Abstand zur Achse, y = Höhe
module tree_silhouette() {
    $fn = 24;
    r_out = d_tree/2 - a_wall_thin;
    r_tip = r_tree_tip;
    h_total = z_tree_top - z_tree_bottom - 2*a_wall_thin;
    h_tier = h_total / (N_tiers - (N_tiers - 1)*tier_overlap);
    z_min = z_tree_bottom + a_wall_thin;

    // Täler runden
    offset(r = -r_tree_round) offset(delta = r_tree_round)
    union() {
        for (i = [0 : N_tiers - 1]) {
            z_b = z_min + i*h_tier*(1 - tier_overlap);
            // Jede Reihe läuft nach oben bis zur Spitze zusammen, das ergibt tiefe Stufen
            r_b = r_tip + (r_out - r_tip)*pow((N_tiers - i)/N_tiers, 0.8);
            x_c = r_b - r_tree_round;
            z_c = z_b + r_tree_round;
            // Berührpunkt der 45°-Unterseite an der gerundeten Astspitze
            x_45 = x_c + r_tree_round*cos(45);
            z_45 = z_c - r_tree_round*sin(45);
            // Die Oberseite läuft höchstens unter 45° nach innen, das hält auch die Decke im Lichtkanal druckbar
            r_t = max(r_tip, r_b - (h_tier - 2*r_tree_round));

            // Unter der Baumunterkante wird die 45°-Fläche abgeschnitten
            intersection() {
                hull() {
                    translate([x_c, z_c]) circle(r = r_tree_round);
                    translate([r_t - r_tree_round, z_b + h_tier - r_tree_round]) circle(r = r_tree_round);
                    translate([-20, z_b]) square([1, h_tier]);
                    // Höhere Reihen: Unterseite läuft unter 45° nach innen und unten
                    if (i > 0) translate([-19, z_45 - (x_45 + 19)]) square(epsilon);
                }
                translate([-30, z_min]) square([d_tree + 30, 2*z_tree_top]);
            }
        }
    }
}

// Außenkontur des Lichtkanals inklusive Kappe
module light_channel_outer() {
    intersection() {
        offset(r = a_wall_thin, $fn = 24) tree_silhouette();
        translate([x_tree_in, 0]) square([d_tree, 2*z_tree_top]);
    }
}

// 2D-Profil quer zur y-Achse symmetrisch extrudieren
module y_slab(y_half) {
    rotate([90, 0, 0]) linear_extrude(height = 2*y_half, center = true) children();
}

// U-Profil, zur Säule offen, mit bündiger Kappe
module light_channel() {
    x_cap = x_tree_in + a_wall_thick + a_glue_gap;  // Kappe beginnt hinter den Stegen
    z_cut = z_top - a_glue_gap;                     // Unterkante der Aussparung für die Deckplatte
    dx = x_cap - x_tree_in + 1;

    difference() {
        union() {
            y_slab(y_light_outer) light_channel_outer();
            // Kappe um die Silhouette
            y_slab(y_leg_out) difference() {
                light_channel_outer();
                tree_silhouette();
                square([x_cap, 2*z_tree_top]);
            }
        }

        // Hohlraum, unten bleibt eine dünne Wand stehen
        y_slab(y_light_inner) intersection() {
            tree_silhouette();
            translate([-d_tree, z_channel_bottom + a_wall_thin]) square([3*d_tree, 2*z_tree_top]);
        }

        // Aussparung für die Deckplatte mit 45°-Schräge
        y_slab(y_leg_out + 1)
            polygon([[x_cap - dx, z_cut - dx], [x_cap, z_cut], [x_cap, z_tree_top + 1], [x_cap - dx, z_tree_top + 1]]);

        // Unten bündig auf dem Baumboden
        translate([0, -y_leg_out - 1, z_tree_bottom - 1])
            cube([d_tree, 2*(y_leg_out + 1), z_channel_bottom - z_tree_bottom + 1]);
    }
}

// Ein Schenkel in der Astebene, liegt auf der -y-Seite des Astes
module tree_leg() {
    y_mid = (y_leg_in + y_leg_out)/2;

    translate([0, -y_mid, 0]) y_slab((y_leg_out - y_leg_in)/2)
        intersection() {
            offset(delta = -a_glue_gap) tree_silhouette();
            translate([x_tree_in, 0]) square([d_tree, 2*z_tree_top]);
        }
}

// Schräger Kegel der Hohlkehle, oben klein und unten groß, dr vergrößert den Radius
module fillet_cone(dr = 0) {
    $fn = fn_fillet;
    hull() {
        translate([fillet_center(x_fillet_top), 0, z_tree_top + 1])
            cylinder(r = fillet_radius(x_fillet_top) + dr, h = epsilon);
        translate([fillet_center(x_fillet_bottom), 0, z_tree_bottom - 1])
            cylinder(r = fillet_radius(x_fillet_bottom) + dr, h = epsilon);
    }
}

// Freiraum für Säule und LED-Streifen über die ganze Höhe
module tree_clearance() {
    translate([0, 0, z_tree_bottom - 2]) linear_extrude(height = z_tree_top - z_tree_bottom + 4)
        union() {
            offset(delta = 0.3) circle(r = r_column, $fn = N_corners);
            for (i = [0 : N_corners - 1])
                rotate(fillet_alpha + i*360/N_corners)
                    translate([a_column - 1, -w_led/2 - 0.1]) square([h_strip + a_strip_gap + 1, w_led + 0.2]);
        }
}

// Bereich zwischen den Schenkeln, auf der zur Säule zeigenden Seite des Kehlenkreises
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

// Geschlossener Boden, Zungen über die volle Astbreite greifen in die Stammnuten
module tree_floor() {
    intersection() {
        translate([-d_tree, -d_tree, z_tree_bottom])
            cube([2*d_tree, 2*d_tree, z_tree_floor - z_tree_bottom]);
        union() {
            for (i = [0 : N_corners - 1])
                rotate(fillet_alpha + i*360/N_corners) y_slab(y_leg_out) light_channel_outer();
            difference() {
                for (i = [0 : N_corners - 1])
                    rotate(i*360/N_corners) difference() {
                        fillet_sector();
                        fillet_cone(0);
                    }
                translate([0, 0, z_tree_bottom - 1])
                    cylinder(r = r_trunk + a_trunk_gap, h = a_wall_thick + 2, $fn = 96);
            }
        }
    }
}

// Konkav gebogene Wand zwischen den beiden Schenkeln, wird nach unten breiter
module tree_fillet() {
    difference() {
        intersection() {
            difference() {
                fillet_cone(a_wall_thick);
                fillet_cone(0);
            }
            fillet_sector();
            // An der Silhouette beider Äste beschneiden
            rotate(fillet_alpha) y_slab(d_tree) offset(delta = -a_glue_gap) tree_silhouette();
            rotate(-fillet_alpha) y_slab(d_tree) offset(delta = -a_glue_gap) tree_silhouette();
        }
        tree_clearance();
    }
}

// Winkelteil aus zwei Schenkeln und Hohlkehle
module tree_corner() {
    alpha = 180/N_corners;
    rotate(alpha) tree_leg();
    mirror([0, 1, 0]) rotate(alpha) tree_leg();
    tree_fillet();
}

// Deckplatte, ihre Ecken folgen den Hohlkehlen
module tree_plate() {
    difference() {
        translate([0, 0, z_top]) linear_extrude(height = a_wall_thick)
            offset(delta = h_strip + a_wall_thick) circle(r = r_column, $fn = N_corners);
        for (i = [0 : N_corners - 1])
            rotate(i*360/N_corners) fillet_cone(0);
    }
}

// Kontur der Deckplatte mit den Hohlkehlen
module tree_plate_outline() {
    difference() {
        offset(delta = h_strip + a_wall_thick) circle(r = r_column, $fn = N_corners);
        for (i = [0 : N_corners - 1])
            rotate(i*360/N_corners)
                translate([fillet_center(x_fillet_plate), 0])
                    circle(r = fillet_radius(x_fillet_plate), $fn = fn_fillet);
    }
}

// Alle Winkelteile mit gemeinsamer Deckplatte, hängt auf der Säulenoberkante
module tree() {
    difference() {
        union() {
            for (i = [0 : N_corners - 1])
                rotate(i*360/N_corners) tree_corner();
            tree_plate();
            tree_floor();
        }
        // Vertiefung für die Spitze
        translate([0, 0, z_tree_top - h_topper_recess]) linear_extrude(height = h_topper_recess + 1)
            offset(delta = -a_wall_thin) tree_plate_outline();
    }
}

// Druckposition: aufrecht, die ebene Unterseite steht auf dem Druckbett
module light_channel_print() {
    translate([0, 0, -z_channel_bottom]) light_channel();
}

module tree_print() {
    translate([0, 0, -z_tree_bottom]) tree();
}
