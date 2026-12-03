# LED Signal Xmas Tree

A parametric LED Christmas tree for 3D printing, designed in OpenSCAD. LED strips on a hollow column shine through translucent light channels in the branches. The electronics sit in the flower pot at the base.

The firmware for the ESP32 is the separate project [led_signal_basis](https://github.com/Theannor/led_signal_basis).

![Rendered model of the LED Christmas tree with the star on the box](images/xmas_tree.png)

> **Status:** The model has been test-printed. The parts fit and the lighting effect works well. The test print used larger dimensions (pot Ø 84 mm, tree 100 mm wide, 6 LEDs per side), the current default has not been printed yet.

## Default configuration

| Property | Value |
|---|---|
| Corners and branches | 4 |
| Branch tiers | 5 |
| LEDs | 24 (6 per side) |
| Tree width | 94 mm |
| Total height | about 156 mm with the star |
| Flower pot | Ø 57 mm at the bottom, Ø 67 mm at the rim, 35 mm high |

## Materials

- 1 × ESP32 D1 mini
- Addressable LED strip, 10 mm wide, 10 mm LED pitch, up to 2 mm high. `N_corners × N_leds` LEDs are required.
- Filament in brown, green, white for the snow cap, gold for the star and translucent
- Glue for the LED strips, LED holder flange, light channels, snow cap and star
- Wire for connecting the strips to each other and to the ESP32
- Solder

## Printed parts

| Part | `build_mode` | Quantity | Filament | Print notes |
|---|---|---:|---|---|
| Box | `box` | 1 | Light brown | Floor on the bed |
| Lid (soil) | `lid` | 1 | Dark brown | Smooth underside on the bed, crumbs on top |
| LED holder | `stem` | 1 | Brown | Flange on the bed, thin 0.8 mm column |
| Tree | `tree` | 1 | Green | Upright on the closed floor, the top plate is printed as a bridge |
| Light channel | `light_channel` | `N_corners` | Translucent | Upright on the closed floor, the cap at the top is printed as a bridge |
| Snow cap | `snowcap` | 1 | White | Variant without star, upright on the flat rim and plug, the ceiling above the tree is a short bridge |
| Snow cap with hole | `snowcap_hole` | 1 | White | Variant for the star, replaces the plain snow cap, printed the same way |
| Star | `star` | 1 | Gold | Only with the hole variant, flat on its back, the pin also lies on the bed |

## Design

- **Box:** Flower pot with a rim and an internal holder for the ESP32, whose rear corners merge into the pot wall. The USB socket sits in a niche with a vertical back wall, whose ceiling runs out into the pot wall at 45°. A hole in the floor is used to push out the board. The version number is raised on the floor inside, next to the holder, and can be read with the board installed and the lid off.
- **Lid:** Sits lowered in the pot, snaps in with noses and has a crumb texture on top as potting soil. A center hole with a notch receives the LED holder.
- **LED holder:** Separate printed part consisting of flange, key, trunk and column. It is inserted through the lid from below. The flange serves as a stop and gluing surface, and the key sets the rotational position.
- **Column:** Regular polygon with 3 to 6 corners, hollow for the wires. Each side face carries an LED strip and has a cable slot below it and a notch above it.
- **Trunk:** The lower part of the column is round. Its grooves receive the branches, center the tree and carry it. Between the lid and the tree it carries a bark texture of irregular vertical furrows, which is only cut inward, so the outer radius stays the same.
- **Tree:** A single part made of corner pieces with a shared top plate, a closed floor and round fillets between the branches. Tongues on the floor engage the trunk grooves and stand on their bottom, a gap of `a_column_gap` remains between the top plate and the column. It has 3 to 5 branch tiers with at most 45° overhang.
- **Light channels:** U-profiles with a thin floor directly in front of the LED strips. They are glued between the legs of the tree and stand flush on the tree floor at the bottom.
- **Snow cap:** Comes in two variants, plain or with a hole for the pin of the star. Its flat rim follows the outline of the tree and the light channels with a thin wall and reaches 2 mm down below the top plate. Above it, the outline runs smoothly into a round dome. A plug sits in an opening of the top plate, which follows the outline of the plate with a normal wall.
- **Star:** A flat five-pointed star of constant thickness with 45° chamfers on both sides, plugged into the snow cap with a short pin. It stands upright and faces the front branch. The rectangular pin is as thick as the star, has the same chamfers and is three chamfers wide. It lies on the print bed together with the star and keeps it from turning. The visible length of the pin follows from the shape of the dome, so that the lower points of the star stay clear of the snow for every `N_corners`. Star and snow cap therefore have to be printed with the same configuration.

| Snow cap | Snow cap with star |
|:---:|:---:|
| ![Snow cap on the tree](images/tip_snowcap.png) | ![Star on the tree](images/tip_star.png) |

## Exporting STL files

```bash
./generator.sh              # all parts to stl/
./generator.sh ~/print      # different target directory
```

A single part or a preview:

```bash
openscad -o tree.stl -D 'build_mode="tree"' build.scad
openscad -o preview.png --imgsize=1024,1024 -D 'build_mode="all"' build.scad
openscad -o section.png --imgsize=1024,1024 -D 'build_mode="section"' build.scad
```

The `section` mode shows the assembly cut open in the y-z plane. It is not a printed part and is therefore not exported by `generator.sh`.

The colors of the `all` and `section` views are only visible in the OpenSCAD preview (F5).

## Key parameters

All dimensions are in millimeters in `defines.scad`.

| Parameter | Meaning |
|---|---|
| `N_corners` | Corners and branches of the tree (3 to 6) |
| `N_tiers` | Branch tiers (3 to 5) |
| `N_leds` | LEDs per column side |
| `w_led`, `l_led`, `h_strip` | Width, LED pitch and height of the strip |
| `d_pot_bottom`, `d_pot_top`, `h_pot` | Diameter at the bottom and at the rim, height of the pot |
| `h_pot_rim`, `a_pot_rim` | Height and protrusion of the pot rim |
| `txt_version`, `h_version`, `a_version_height` | Version number in the pot, its font size and height |
| `h_lid_drop` | Drop of the lid below the top edge of the pot |
| `N_soil`, `d_soil`, `h_soil`, `seed_soil` | Number, size, height and distribution of the soil crumbs |
| `h_stem_flange`, `a_stem_flange`, `a_stem_gap` | Flange of the LED holder and clearance in the lid hole |
| `d_bark`, `w_bark`, `l_bark`, `a_bark`, `seed_bark` | Depth, width, length, spacing and distribution of the bark furrows on the trunk |
| `d_tree` | Tree width at the lowest tier |
| `h_trunk` | Height of the trunk below the LEDs |
| `h_cable_slot` | Height of the cable slots and of the notches at the top of the column |
| `a_cable_slot_gap` | Distance between the cable slots and the LEDs |
| `a_column_gap` | Gap between the top of the column and the top plate of the tree, the tree stands on the trunk grooves |
| `w_light_channel` | Inner width of the light channels |
| `tip_style` | Tip shown in the `all` and `section` views: `snowcap` (plain) or `star` (snow cap with hole and star) |
| `h_snow` | Height of the snow dome above the top plate |
| `h_snow_rim` | How far the flat rim of the snow cap reaches down below the top plate, must equal `h_tip_recess` |
| `d_star`, `d_star_notch`, `h_star` | Diameter of the star across the tips (before rounding) and across the inner corners, thickness |
| `l_star_pin`, `a_star_pin_gap` | Depth of the pin in the snow cap, clearance |
| `c_star` | Chamfer of the star and the pin, the pin is `3 × c_star` wide |
| `a_star_gap` | Smallest distance between star and snow |
| `a_glue_gap`, `a_trunk_gap`, `a_tip_gap`, `a_snow_gap` | Clearance at glue joints, trunk grooves, plug opening and snow cap |

## Assembly

1. Start by gluing the lid and the LED holder together: insert the LED holder through the lid from below, guide the key into the notch and glue the flange to the lid from below.
2. Prepare `N_corners` LED strips with `N_leds` LEDs each. Do not glue them to the holder yet.
3. Prepare the wires. Start with the wire from the ESP32 to the start of the first LED strip. It is routed from below through the hollow column and out of the cable slot below the first side face to the strip.
4. Solder this wire on both ends.
5. Connect the end of the first strip to the start of the second with a short wire over the top of the LED holder, through the notches. Note that the second strip has to point downward (data direction). Solder both ends.
6. Continue in the same way with all other strips. The data direction alternates up, down, up, down, so the connections alternate between the top (notches) and the bottom (cable slots) and no wire runs the length of the column.
7. Glue all LED strips onto the side faces of the column.
8. Press the ESP32 into the holder in the box, with the USB socket facing the opening.
9. Snap the lid into the box.
10. Slide the light channels between the legs of the tree from the outside and glue them in place.
11. Lower the tree over the column from above so that the branches engage the grooves in the trunk.
12. Place the snow cap (plain or with hole) on top of the tree, with the plug in the opening of the top plate and the long side of the hole pointing toward the front branch, and glue it in place.
13. For the variant with hole: plug the pin of the star into the hole and glue it in place.

## Releases

Versions follow the scheme `<year>.<number>`, for example `2026.1`. The number starts at 1 every year. `txt_version` in `defines.scad` is the only place where the version is set. It appears in the pot and becomes the git tag.

1. Export the parts of the new version and print them:

   ```bash
   ./generator.sh stl/2026.1
   ```

2. If the test print fails, fix the model, commit and export again. The number stays the same until it is released.
3. If it works, update the status at the top of this file, commit and run `./release.sh`. It requires a clean `main`, runs `check.sh`, makes sure that the STLs in `stl/<version>/` match the model, packs them with the sources into `stl/release/` and creates the tag locally. With `--dry-run` it creates no tag.
4. Push the tag and create the GitHub release with the two commands printed by `release.sh`.
5. Increase `txt_version` before changing the model again.

## License

This project is licensed under the
[CERN Open Hardware Licence Version 2 – Strongly Reciprocal](LICENSE) (CERN-OHL-S-2.0).

The included fonts *Space Mono* (logo) and *Pathway Gothic One* (version number) are licensed under the
SIL Open Font License 1.1 (see [Space Mono](fonts/Space_Mono/OFL.txt) and
[Pathway Gothic One](fonts/Pathway_Gothic_One/OFL.txt)).
