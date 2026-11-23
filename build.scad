// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Einstieg zum Rendern, Auswahl über build_mode
// Kommandozeile: openscad -o out.stl -D 'build_mode="all"' build.scad

build_mode = "all"; // [all, section, box, lid, stem, tree, light_channel, topper]

// include statt use, damit Parameter von der Kommandozeile in allen Teilen gelten
include <defines.scad>
include <box.scad>
include <lid.scad>
include <stem.scad>
include <tree.scad>
include <topper.scad>

if (build_mode == "all") assembly();
else if (build_mode == "section") section();
else if (build_mode == "box") box();
else if (build_mode == "lid") lid();
else if (build_mode == "stem") stem_print();
else if (build_mode == "tree") tree_print();
else if (build_mode == "light_channel") light_channel_print();
else if (build_mode == "topper") topper_print();
else assert(false, str("Unbekannter build_mode: ", build_mode));

// Teile der Gesamtansicht: Name, Farbe, Deckkraft, transparente Teile zuletzt
assembly_parts = [
    ["box", "BurlyWood", 1],
    ["lid", "#3B2412", 1],
    ["stem", "#5C3317", 1],
    ["tree", "ForestGreen", 1],
    ["topper", "Gold", 1],
    ["light_channel", "White", 0.8]
];

// Ein Teil an seiner Einbauposition
module assembly_part(part) {
    if (part == "box") box();
    if (part == "lid") translate([0, 0, z_lid_seat]) lid();
    translate([0, 0, h_pot - h_lid]) {
        if (part == "stem") stem();
        if (part == "tree") rotate(a_tree_rot) tree();
        if (part == "topper") translate([0, 0, z_tree_top - h_topper_recess]) topper();
        if (part == "light_channel")
            for (i = [0 : N_corners - 1])
                rotate(a_tree_rot + 180/N_corners + i*360/N_corners) light_channel();
    }
}

// Gesamtansicht: alle Teile an ihrer Einbauposition
module assembly() {
    for (p = assembly_parts)
        color(p[1], p[2]) assembly_part(p[0]);
}

// Schnitt in der y-z-Ebene, die Hälfte x <= 0 bleibt stehen
// render() je Teil gibt auch den Schnittflächen in F5 die Teilefarbe
module section() {
    for (p = assembly_parts)
        color(p[1], p[2]) render(convexity = 10) intersection() {
            assembly_part(p[0]);
            translate([-a_section, -a_section/2, -a_section/2]) cube(a_section);
        }
}
