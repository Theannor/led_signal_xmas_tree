// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Rendering entry point, selection via build_mode
// Command line: openscad -o out.stl -D 'build_mode="all"' build.scad

build_mode = "all"; // [all, section, pot_d1_mini, pot_s3_mini, lid, stem, tree, light_channel, snowcap, snowcap_hole, star]

// include instead of use, so that command-line parameters apply in all parts
include <defines.scad>
include <pot.scad>
include <lid.scad>
include <stem.scad>
include <tree.scad>
include <snowcap.scad>
include <star.scad>

if (build_mode == "all") assembly();
else if (build_mode == "section") section();
else if (build_mode == "pot_d1_mini") pot();
else if (build_mode == "pot_s3_mini") pot();
else if (build_mode == "lid") lid();
else if (build_mode == "stem") stem_print();
else if (build_mode == "tree") tree_print();
else if (build_mode == "light_channel") light_channel_print();
else if (build_mode == "snowcap") snowcap_print();
else if (build_mode == "snowcap_hole") snowcap_hole_print();
else if (build_mode == "star") star_print();
else assert(false, str("Unknown build_mode: ", build_mode));

// Parts of the assembly view: name, color, opacity, transparent parts last
// button is not printed, it only shows the push button in its pocket
// Only the pot for the selected board esp_board is shown
assembly_parts = [
    ["pot_d1_mini", "BurlyWood", 1],
    ["pot_s3_mini", "BurlyWood", 1],
    ["button", "#333333", 1],
    ["lid", "#3B2412", 1],
    ["stem", "#5C3317", 1],
    ["tree", "ForestGreen", 1],
    ["snowcap", "Snow", 1],
    ["snowcap_hole", "Snow", 1],
    ["star", "Gold", 1],
    ["light_channel", "White", 0.8]
];

// One part in its installed position
module assembly_part(part) {
    if (part == "pot_d1_mini" && esp_board == "d1_mini") pot();
    if (part == "pot_s3_mini" && esp_board == "s3_mini") pot();
    if (part == "button") button_place() translate([0, 0, z_button_base]) button_model();
    if (part == "lid") translate([0, 0, z_lid_seat]) lid();
    translate([0, 0, h_pot - h_lid]) {
        if (part == "stem") stem();
        if (part == "tree") rotate(a_tree_rot) tree();
        // Only the selected tip: snow cap alone, or snow cap with hole and star
        translate([0, 0, z_tree_top - h_tip_recess]) {
            if (part == "snowcap" && tip_style == "snowcap") snowcap();
            if (part == "snowcap_hole" && tip_style == "star") snowcap_hole();
            if (part == "star" && tip_style == "star") star();
        }
        if (part == "light_channel")
            for (i = [0 : N_corners - 1])
                rotate(a_tree_rot + 180/N_corners + i*360/N_corners) light_channel();
    }
}

// Assembly view: all parts in their installed positions
module assembly() {
    for (p = assembly_parts)
        color(p[1], p[2]) assembly_part(p[0]);
}

// Section in the y-z plane, the half x <= 0 remains
// render() per part also gives the cut faces the part color in F5
module section() {
    for (p = assembly_parts)
        color(p[1], p[2]) render(convexity = 10) intersection() {
            assembly_part(p[0]);
            translate([-a_section, -a_section/2, -a_section/2]) cube(a_section);
        }
}
