# LED Signal Xmas Tree

A parametric LED Christmas tree for 3D printing, designed in OpenSCAD. LED strips on a hollow column shine through translucent light channels in the branches. The electronics sit in the flower pot at the base.

It is part of the LED signal project:

- [led_signal_basis](https://github.com/Theannor/led_signal_basis) – the ESP32 firmware (Wi-Fi, web site, REST API, Bluetooth LE, ESP-NOW)
- [led_signal_crystals](https://codeberg.org/Theannor/led_signal_crystals) – 3D-printed crystal case for a 4 × 4 LED matrix
- **led_signal_xmas_tree** (this repository) – the 3D-printed Christmas tree
- [led_signal_desktop_ble_controller](https://codeberg.org/Theannor/led_signal_desktop_ble_controller) – desktop app that shows your PC's status on the lamp

![Rendered model of the LED Christmas tree with the star on the pot](images/xmas_tree.png)

> **Status:** Release 2026.3 has been test-printed and assembled in the default configuration with the ESP32 D1 mini (`pot_d1_mini`). The lid is centered by crush ribs, the ESP32 holder and the push button holder hold their parts without play, and everything fits. The variant `pot_s3_mini` has not been test-printed yet.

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

- 1 × ESP32 D1 mini, or 1 × ESP32-S3 Super Mini with the pot variant `pot_s3_mini`
- 1 × tactile push button 6 × 6 mm, 11 mm high without the pins, THT with 4 pins
- Addressable LED strip, 10 mm wide, 10 mm LED pitch, up to 2 mm high. `N_corners × N_leds` LEDs are required.
- Filament in brown, green, white for the snow cap, gold for the star and translucent
- Glue for the LED strips
- Wire for connecting the strips to each other and to the ESP32
- Solder

## Printed parts

| Part | `build_mode` | Quantity | Filament | Print notes |
|---|---|---:|---|---|
| Pot D1 mini | `pot_d1_mini` | 1 | Light brown | Floor on the bed, for the ESP32 D1 mini |
| Pot S3 mini | `pot_s3_mini` | 1 | Light brown | Alternative to `pot_d1_mini`, for the ESP32-S3 Super Mini, printed the same way |
| Lid (soil) | `lid` | 1 | Dark brown | Smooth underside on the bed, crumbs on top |
| LED holder | `stem` | 1 | Brown | Lower end of the trunk on the bed, a brim is recommended, thin 0.8 mm column |
| Tree | `tree` | 1 | Green | Upright on the closed floor, the top plate is printed as a bridge |
| Light channel | `light_channel` | `N_corners` | Translucent | Upright on the closed floor, the cap at the top is printed as a bridge |
| Snow cap | `snowcap` | 1 | White | Variant without star, upright on the flat rim and plug, the ceiling above the tree is a short bridge |
| Snow cap with hole | `snowcap_hole` | 1 | White | Variant for the star, replaces the plain snow cap, printed the same way |
| Star | `star` | 1 | Gold | Only with the hole variant, flat on its back, the pin also lies on the bed |

## Design

- **Pot:** Flower pot with a rim and an internal holder for the ESP32. It comes in two variants: `pot_d1_mini` for the ESP32 D1 mini (31.5 mm wide) and `pot_s3_mini` for the ESP32-S3 Super Mini (18.2 mm wide), selected by `esp_board`. For the D1 mini the rear corners of the holder merge into the pot wall and are cut off at its outer side. Boards differ in length, the holder takes boards from `l_esp_min` to `l_esp_max` (D1 mini 38.5 to 40 mm, S3 Super Mini 23.2 to 23.7 mm): a spring leaf behind the board, hanging on one rear corner, pushes it with a bump against the USB wall, and two flexible side tongues near the rear end hold it down with a rounded nose each, overlapping the board edge by half of `a_esp_clamp`, independent of its length. Leaf and tongues start on the build plate in slots through the floor, so they print without supports and can move freely. The USB socket sits in a niche with a vertical back wall, whose ceiling runs out into the pot wall at 45°. A hole in the floor is used to push out the board. The logo on the underside lies on the side away from the floor slots and the hole, at least `a_logo_slot` away from them. The version number is raised on the floor inside, next to the holder, and can be read with the board installed and the lid off. A holder at the top of the wall carries the push button directly below the lid, at the back in the gap between two branches nearest to the USB side (+y). If that gap lies closer than `a_button_usb` to +y, as with an odd `N_corners`, the button moves to `a_button_usb` beside +y, so that its pins stay clear of the material around the USB niche. The holder lies about 13 mm above a corner of the board, insert the board before the button. It is a rib between the two pin rows, as wide as the body, whose underside falls at 45° toward the pot wall, with a `t_button_stop` thick stop at its inner end. On each side of the rib, at a distance of `a_button_guide`, stands a `t_button_guide` thick guide of the same shape without the stop. The pins and their wires run down in the two gaps, and the guides keep the button from wobbling. The gaps are open at the top, so the button can be put on with the wires already soldered to its pins. The stop and the pot wall hold it along the radius, the hole in the lid holds its stem across. The body sits completely below the lid. A key rib on the wall above the lid seat, opposite the button, makes the position of the lid unique. `N_pot_rib` vertical crush ribs on the wall above the lid seat, offset from those of the lid and clear of the noses and the key rib, squeeze the edge of the lid as well. They center lids without crush ribs too, from releases before 2026.3. A 45° lead-in at their upper end ends flush with the top face of the lid.
- **Lid:** Sits lowered in the pot, snaps in with noses and has a crumb texture on top as potting soil. A center hole with a notch receives the LED holder, a 45° countersink at its top carries the cone of the holder. The stem of the push button pokes through a hole near the edge, and the area around it is free of crumbs. The underside of the lid is flat, without overhang, and keeps the button on its holder with `a_button_play` of vertical play without pressing on it. The stem of the 6 × 6 × 11 mm button then stands about 3.2 mm above the top face and about 0.2 mm above the rim of the pot. A 45° lead-in at the underside of the hole guides the stem when the lid is put on. A notch in the edge receives the key rib of the pot. `N_lid_rib` vertical crush ribs on the edge, clear of the noses and the notch, are squeezed by the pot wall when the lid is pressed in, center it without play and let both noses engage fully. A 45° lead-in at their lower end guides the lid into the pot.
- **LED holder:** Separate printed part consisting of trunk, cone, key and column. It is inserted through the lid from above and snaps in without glue. A 45° cone at the trunk foot sits flush in the countersink of the lid hole, it carries all forces from above, such as pushing on the tree or changing the tip, and centers the holder. The key sets the rotational position. The trunk reaches `h_stem_below` below the lid, where `N_stem_snap` spring tongues are slit into its wall, each attached to a closed ring at the lower end and free at the top. Their noses have a 45° lead-in below and a flat top face that catches the underside of the lid, so the holder cannot be pulled out. To remove it, press the tongues inward from below. The logo is engraved small in the trunk wall between the two rear tongues, hidden in the pot.
- **Column:** Regular polygon with 3 to 6 corners, hollow for the wires. Each side face carries an LED strip and has a cable slot below it and a notch above it.
- **Trunk:** The lower part of the column is round. Its grooves receive the branches, center the tree and carry it. A crush rib in the middle of each groove bottom is squeezed by the inner edge of the branch when the tree is pushed on and holds it without glue. Between the lid and the tree it carries a bark texture of irregular vertical furrows, which is only cut inward, so the outer radius stays the same.
- **Tree:** A single part made of corner pieces with a shared top plate, a closed floor and round fillets between the branches. Tongues on the floor engage the trunk grooves and stand on their bottom, a gap of `a_column_gap` remains between the top plate and the column. It has 3 to 5 branch tiers with at most 45° overhang. The logo is engraved in the underside of the floor below the front branch, next to the trunk, and runs along the branch.
- **Light channels:** U-profiles with a thin floor directly in front of the LED strips. They are slid between the legs of the tree from the outside and stand flush on the tree floor at the bottom. A vertical ridge with 45° faces on each side wall snaps into a groove on the inside of the leg. The ridges sit close to the free edge of the side walls, which spring inward, and start `a_light_snap_bottom` above the floor, where the floor would stiffen the walls.
- **Snow cap:** Comes in two variants, plain or with a hole for the pin of the star. Its flat rim follows the outline of the tree and the light channels with a thin wall and reaches 2 mm down below the top plate. Above it, the outline runs smoothly into a round dome. A plug sits in an opening of the top plate, which follows the outline of the plate with a normal wall. A crush rib in the middle of each side of the plug is squeezed when the snow cap is pressed in and holds it without glue.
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
openscad -o preview.png --imgsize=1024,1024 --render --backend=manifold -D 'build_mode="all"' build.scad
openscad -o section.png --imgsize=1024,1024 -D 'build_mode="section"' build.scad
```

The `section` mode shows the assembly cut open in the y-z plane. It is not a printed part and is therefore not exported by `generator.sh`.

The `all` and `section` views show the pot for the ESP32 D1 mini. For the ESP32-S3 Super Mini add `-D 'esp_board="s3_mini"'`. The part `pot_s3_mini` selects this board by itself.

The colors of the `all` and `section` views are visible in the OpenSCAD preview (F5) and in a render with the Manifold backend. The preview of the `all` view exceeds the CSG normalization limit of OpenSCAD and stays empty, so it is rendered with `--render --backend=manifold`.

The README image `images/xmas_tree.png` is created with:

```bash
openscad -o images/xmas_tree.png --imgsize=1200,1600 --colorscheme=Tomorrow --viewall --autocenter --render --backend=manifold build.scad
```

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
| `esp_board` | Board in the pot: `d1_mini` (part `pot_d1_mini`) or `s3_mini` (part `pot_s3_mini`), set by the part, set by hand only for the `all` and `section` views |
| `w_esp_*`, `l_esp_min_*`, `l_esp_max_*`, `h_esp_*` | Width, length range and thickness of the board, `_d1` for the D1 mini, `_s3` for the S3 Super Mini |
| `l_esp_clamp_*`, `t_esp_spring_*`, `a_esp_spring_tip_*` | Rear corner pieces of the holder, thickness of the spring leaf and distance of its free end, per board |
| `txt_version`, `h_version`, `a_version_height` | Version number in the pot, its font size and height |
| `h_logo_tree` | Font size of the logo on the underside of the tree floor, below the front branch |
| `h_logo_stem`, `a_logo_depth_stem` | Font size and engraving depth of the logo on the trunk below the lid, between two spring tongues |
| `h_lid_drop` | Drop of the lid below the top edge of the pot |
| `s_button`, `h_button_body`, `h_button`, `d_button_stem` | Body size, body height, height to the top of the stem and stem diameter of the push button |
| `a_button_play` | Vertical play of the button between its holder and the lid, sets how far the stem stands above the lid |
| `a_button_usb` | Smallest angle between the push button and the USB side (+y), keeps its pins clear of the material around the USB niche |
| `w_button_web` | Width of the rib that carries the push button, between its pin rows |
| `t_button_stop` | Thickness of the stop at the inner end of the button holder |
| `a_button_guide`, `t_button_guide` | Gap between the rib and the guides beside it, for pins and wires, and thickness of the guides |
| `N_soil`, `d_soil`, `h_soil`, `seed_soil` | Number, size, height and distribution of the soil crumbs |
| `a_stem_cone`, `a_stem_gap` | Protrusion and depth of the 45° cone of the LED holder in the countersink of the lid, and clearance in the lid hole |
| `h_stem_below` | Length of the trunk below the lid, carries the spring tongues |
| `N_stem_snap`, `w_stem_snap`, `t_stem_snap` | Number, width and thickness of the spring tongues of the LED holder |
| `d_stem_snap` | Protrusion of the snap-fit noses beyond the trunk, the overlap with the underside of the lid is `d_stem_snap - a_stem_gap` |
| `d_bark`, `w_bark`, `l_bark`, `a_bark`, `seed_bark` | Depth, width, length, spacing and distribution of the bark furrows on the trunk |
| `d_tree` | Tree width at the lowest tier |
| `h_trunk` | Height of the trunk below the LEDs |
| `N_lid_rib`, `a_lid_rib` | Number of crush ribs on the edge of the lid and angle of the first one from +x, the ribs must stay clear of the snap-fit noses at ±y and of the key rib |
| `d_lid_rib`, `w_lid_rib` | Overlap of the crush ribs on the lid with the pot wall and their base width, also of the crush ribs on the pot with the edge of the lid |
| `N_pot_rib`, `a_pot_rib` | Number of crush ribs on the pot wall at the lid seat and angle of the first one from +x, the ribs must stay clear of the snap-fit noses at ±y, of the key rib and of the crush ribs of the lid |
| `d_trunk_rib`, `w_trunk_rib` | Overlap and base width of the crush ribs in the trunk grooves |
| `h_cable_slot` | Height of the cable slots and of the notches at the top of the column |
| `a_cable_slot_gap` | Distance between the cable slots and the LEDs |
| `a_column_gap` | Gap between the top of the column and the top plate of the tree, the tree stands on the trunk grooves |
| `w_light_channel` | Inner width of the light channels |
| `d_light_snap` | Protrusion of the snap ridges beyond the side walls of the light channels, the overlap with the legs is `d_light_snap - a_channel_gap` |
| `a_light_snap_edge`, `a_light_snap_bottom` | Distance of the snap ridges from the inner edge of the side wall and ridge-free height above the bottom of the light channel |
| `tip_style` | Tip shown in the `all` and `section` views: `snowcap` (plain) or `star` (snow cap with hole and star) |
| `h_snow` | Height of the snow dome above the top plate |
| `d_tip_rib`, `w_tip_rib` | Overlap and base width of the crush ribs on the plug of the snow cap |
| `h_snow_rim` | How far the flat rim of the snow cap reaches down below the top plate, must equal `h_tip_recess` |
| `d_star`, `d_star_notch`, `h_star` | Diameter of the star across the tips (before rounding) and across the inner corners, thickness |
| `l_star_pin`, `a_star_pin_gap` | Depth of the pin in the snow cap, clearance |
| `c_star` | Chamfer of the star and the pin, the pin is `3 × c_star` wide |
| `a_star_gap` | Smallest distance between star and snow |
| `a_channel_gap`, `a_trunk_gap`, `a_tip_gap`, `a_snow_gap` | Clearance between light channels and tree, at trunk grooves, plug opening and snow cap |

## Assembly

The photos show the test print. Click a photo to enlarge it.

1. Prepare all printed parts, some wire, the ESP32 and the soldering tools.

   <a href="images/build01.jpg"><img src="images/build01.jpg" width="260" alt="Printed parts, ESP32, wire and tools on the work mat"></a>

2. Start with the lid and the LED holder.

   **TODO:** Insert image for this step

3. Insert the LED holder through the lid from above, guide the key into the notch and press until the cone rests in the countersink and the noses snap in under the lid. No glue is needed.

   **TODO:** Insert image for this step

4. Prepare the tree and the `N_corners` light channels. Slide each light channel between the legs of the tree from the outside until the ridges on its side walls snap into the grooves of the legs and it stands on the tree floor. No glue is needed.

   **TODO:** Insert image for this step

   <a href="images/build05.jpg"><img src="images/build05.jpg" width="260" alt="Tree and light channels"></a>

5. Prepare `N_corners` LED strips with `N_leds` LEDs each and some wire. Do not glue the strips to the column yet.

   <a href="images/build08.jpg"><img src="images/build08.jpg" width="195" alt="LED strips and wires"></a>

6. Mind the data direction, shown by the arrows on the strips: the signal runs from the ESP32 to strip 1, then to strip 2 and so on. On the column, strip 1 points upward, strip 2 downward, strip 3 upward again. Connect the end of strip 1 to the start of strip 2 with short wires, which later run over the top of the column through the notches. Solder longer wires to the start of strip 1 (to the ESP32) and to the end of strip 2 (to strip 3).

   <a href="images/build09.jpg"><img src="images/build09.jpg" width="195" alt="Strip 1 and strip 2 connected with short wires"></a>
   <a href="images/build10.jpg"><img src="images/build10.jpg" width="400" alt="Strips 1 and 2 with long wires at both ends"></a>

7. Feed the wires at the start of strip 1 into the cable slot below its side face and pull them down through the hollow column until they come out under the lid.

   <a href="images/build11.jpg"><img src="images/build11.jpg" width="195" alt="Wires of strip 1 coming out under the lid"></a>

8. Feed the wires at the end of strip 2 into the cable slot below its side face and out of the cable slot of the next side face.

   <a href="images/build12.jpg"><img src="images/build12.jpg" width="195" alt="Wires of strip 2 coming out of the next cable slot"></a>

9. Solder strip 3 to these wires and continue in the same way with the remaining strips. The connections alternate between the notches at the top and the cable slots at the bottom, so no wire runs the length of the column. Tape the wires coming out under the lid to its underside.

   **TODO:** Insert image for this step

10. Glue the strips onto the side faces of the column and hold them with short rubber bands until the glue is dry.

    <a href="images/build14.jpg"><img src="images/build14.jpg" width="260" alt="Strips glued to the column and held with rubber bands"></a>

11. Solder two wires to diagonally opposite pins of the push button, the pins of one row are connected inside. Solder on the outside of the pins, so the rib of the holder still fits between the rows. Solder the wires coming out under the lid and the two wires of the button to the ESP32, the button to a GPIO and to GND. Put the ESP32 into the holder in the pot, with the USB socket facing the opening: first push its rear edge against the bump of the spring leaf, then lower the USB end in front of the opening and let the spring push it forward, finally press the rear end down until it snaps under the noses of the side tongues. Insert the board before the button, the holder of the button lies above a corner of the board.

    **TODO:** Insert image for this step

    <a href="images/build15.jpg"><img src="images/build15.jpg" width="195" alt="Wires soldered to the ESP32"></a>

12. Put the button onto the holder at the top of the pot, pins down, with the rib between the two pin rows and the body against the stop. The rib fills the space between the rows, bend the pins slightly outward if they do not slip over it. Lead the wires down through the gaps between the rib and the guides on both sides.

    **TODO:** Insert image for this step

13. Tuck the wires into the pot and snap the lid in, with its notch on the key rib of the pot, so that the stem of the button pokes through the hole and stands about 3 mm above the lid. Be gentle so the solder joints do not break.

    **TODO:** Insert image for this step

14. Lower the tree over the column from above until the branches engage the grooves in the trunk. Press it down the last few millimeters until it stands on the bottom of the grooves, the crush ribs hold it. If it jams, check the wires and the strips.

    <a href="images/build18.jpg"><img src="images/build18.jpg" width="195" alt="Tree lowered over the column"></a>

15. For the variant with the star: plug the pin of the star into the snow cap with hole, it holds without glue. Place the snow cap on top of the tree, with the plug in the opening of the top plate and the long side of the hole pointing toward the front branch, and press it down until it rests on the tree. No glue is needed.

    <a href="images/build19.jpg"><img src="images/build19.jpg" width="260" alt="Snow cap with hole and star"></a>
    <a href="images/build20.jpg"><img src="images/build20.jpg" width="260" alt="Star plugged into the snow cap"></a>
    <a href="images/build21.jpg"><img src="images/build21.jpg" width="195" alt="Snow cap placed on the tree"></a>

16. Without the star, use the plain snow cap in the same way.

## Releases

Versions follow the scheme `<year>.<number>`, for example `2026.1`. The number starts at 1 every year. `txt_version` in `defines.scad` is the only place where the version is set. It appears in the pot, with a hyphen instead of the dot, because a dot that small does not print, and becomes the git tag.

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

Source location: <https://github.com/Theannor/led_signal_xmas_tree>

The included fonts *Space Mono* (logo) and *Pathway Gothic One* (version number) are licensed under the
SIL Open Font License 1.1 (see [Space Mono](fonts/Space_Mono/OFL.txt) and
[Pathway Gothic One](fonts/Pathway_Gothic_One/OFL.txt)).
