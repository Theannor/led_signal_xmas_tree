// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Source location: https://github.com/Theannor/led_signal_xmas_tree
// Shared parameters, include with: include <defines.scad>
// All lengths in mm

// ============================================================================
// Adjustable parameters
// ============================================================================

// Tree
N_corners = 4;          // Number of tree corners, 3 to 6 (see README.md)
N_tiers = 5;            // Number of branch tiers, 3 to 5 (see README.md)
d_tree = 94;            // Tree diameter at the lowest tier (see README.md)
h_trunk = 20;           // Height of the trunk below the LEDs (see README.md)
r_tree_round = 2;       // Rounding of the silhouette
fn_fillet = 144;        // Segments per full circle of the fillets

// LED strip
N_leds = 6;             // Number of LEDs per column side (see README.md)
w_led = 10;             // Width of the LED strip (see README.md)
l_led = 10;             // Length of one LED in the strip (see README.md)
h_strip = 2;            // Height of the LED strip, distance of the branches from the column (see README.md)
a_strip_gap = 0.3;      // Clearance between LED strip and tree when sliding it on

// Walls
a_wall_thick = 2;       // normal walls
a_wall_thin = 0.8;      // thin walls

// Flower pot for ESP32 D1 mini or ESP32-S3 Super Mini
d_pot_bottom = 57;      // Outer diameter at the bottom (see README.md)
d_pot_top = 67;         // Largest outer diameter, at the rim (see README.md)
h_pot = 35;             // Total height (see README.md)
h_pot_rim = 9;          // Height of the rim including the 45° transition (see README.md)
a_pot_rim = 2;          // Protrusion of the rim beyond the cone (see README.md)
c_pot = 0.6;            // Chamfer at top and bottom
fn_pot = 96;            // Segments of pot and lid
a_esp_gap = 0.5;        // Minimum clearance to the inner wall, for the front holder corners and the board, the rear holder corners may reach into the wall

// ESP32 board in the pot: d1_mini (part pot_d1_mini) or s3_mini (part pot_s3_mini), set automatically for the parts,
// set by hand for the all and section views (see README.md)
esp_board = build_mode == "pot_s3_mini" ? "s3_mini" : "d1_mini";

// ESP32 D1 mini
w_esp_d1 = 31.5;        // Width of the board
l_esp_min_d1 = 38.5;    // Length of the shortest board, the boards of different makers differ
l_esp_max_d1 = 40;      // Length of the longest board
h_esp_d1 = 1.2;         // Thickness of the board
l_esp_clamp_d1 = 5;     // Width of the rear corner pieces of the holder, the spring leaf hangs on one of them
t_esp_spring_d1 = 1.5;  // Thickness of the spring leaf behind the board
a_esp_spring_tip_d1 = 3;    // Distance of the free end of the spring leaf from the rear corner piece at +x, keeps its floor slot clear of the pot wall

// ESP32-S3 Super Mini, USB-C flush with the front edge, on top of the board
w_esp_s3 = 18.2;        // Width of the board
l_esp_min_s3 = 23.2;    // Length of the shortest board
l_esp_max_s3 = 23.7;    // Length of the longest board
h_esp_s3 = 1.0;         // Thickness of the board
l_esp_clamp_s3 = 3;     // Width of the rear corner pieces of the holder, the spring leaf hangs on one of them
t_esp_spring_s3 = 1.0;  // Thickness of the spring leaf behind the board
a_esp_spring_tip_s3 = 1;    // Distance of the free end of the spring leaf from the rear corner piece at +x

// Holder, the same for both boards
h_esp_air = 3;          // Air gap below the board
a_esp_overlap = 2.4;    // Support width of the board, both sides combined
a_esp_clamp = 1;        // Diameter of the rounded side noses, they overlap the board edge by half of it
l_esp_nose = 6;         // Length of the flexible side tongues with the noses
a_esp_nose_inset = 1;   // Distance of the free end of the tongues from the rear edge of the shortest board
a_esp_nose_slot = 0.5;  // Slot around the side tongues
a_esp_preload = 0.4;    // Preload of the spring leaf against the shortest board
a_esp_spring_gap = 0.4; // Clearance around the spring leaf and in the floor slots

// USB socket
w_usb = 9.4;            // Width of the opening
h_usb = 3.8;            // Height of the opening
a_usb_wall = 1.6;       // Remaining wall at the socket
d_usb_plug = 10;        // Height of the recess for the plug
d_press_hole = 4;       // Hole in the floor for pushing out the board

// Lid
h_lid = 4;              // Thickness of the lid, sits flush in the pot
a_lid_gap = 0.3;        // Clearance between lid and pot per side
l_lid_nose = 7;         // Length of the snap-fit nose
a_lid_nose_gap = 0.2;   // Clearance of the snap-fit nose in its groove per side, prevents rotation
h_lid_drop = 3;         // Drop of the lid's top face below the top edge of the pot (see README.md)
w_lid_key = 3;          // Width of the key rib on the pot wall, makes the position of the lid unique
d_lid_key = 1.2;        // Protrusion of the key rib beyond the lid seat
a_lid_key_gap = 0.2;    // Clearance of the key rib in the notch of the lid per side
N_lid_rib = 6;          // Number of crush ribs on the edge of the lid, they center it in the pot without play (see README.md)
a_lid_rib = 45;         // Angle of the first crush rib from +x, the others follow evenly, clear of the snap-fit noses at ±y and of the key rib (see README.md)
d_lid_rib = 0.2;        // Overlap of the crush ribs with the pot wall (see README.md)
w_lid_rib = 1.2;        // Base width of the crush ribs (see README.md)
N_pot_rib = 6;          // Number of crush ribs on the pot wall at the lid seat, they also center lids without ribs (see README.md)
a_pot_rib = 67.5;       // Angle of the first crush rib on the pot wall from +x, the others follow evenly, clear of the snap-fit noses, the key rib and the ribs of the lid (see README.md)

// Push button: tactile switch 6×6 mm, THT, in a pocket below the lid, the stem pokes through a hole in the lid
s_button = 6;           // Edge length of the body (see README.md)
h_button_body = 3.5;    // Height of the body without the stem (see README.md)
h_button = 11;          // Height from the underside of the body to the top of the stem (see README.md)
d_button_stem = 3.5;    // Diameter of the round stem (see README.md)
w_button_pins = 6.5;    // Distance of the two pin rows, across the pocket
l_button_pins = 4.5;    // Distance of the two pins in a row
t_button_pin = 0.7;     // Width of a pin
l_button_pin = 3.5;     // Length of the pins below the body
a_button_gap = 0.2;     // Clearance of the body in the pocket per side
w_button_web = 6;       // Width of the rib below the body that carries the button, between the pin rows, the pins may be bent slightly outward (see README.md)
a_button_solder = 1;    // Room for solder joint and wire around each pin, soldered on the outside of the pin rows
c_button_hole = 0.5;    // 45° lead-in at the underside of the hole in the lid, guides the stem when the lid is put on
t_button_stop = 2;      // Thickness of the stop at the inner end of the button holder, thinner stops break off
a_button_guide = 1.5;   // Gap between the rib and the guide on each side of it, for the pins and their wires
t_button_guide = 2;     // Thickness of the guides beside the rib
a_button_edge = 0.5;    // Distance of the button pocket from the lid edge, in addition to a_wall_thin, moves the button inward
a_button_hole_gap = 0.3;    // Clearance of the stem in the hole of the lid per side
a_button_play = 0.3;    // Vertical play of the button between its holder and the underside of the lid, the lid must not press on it (see README.md)
a_button_usb = 30;      // Smallest angle between the button and +y, keeps the pins clear of the material around the USB niche (see README.md)

// Soil texture on the lid
N_soil = 600;           // Number of crumbs (see README.md)
d_soil = 3;             // Largest base diameter of a crumb (see README.md)
h_soil = 0.8;           // Largest height of a crumb (see README.md)
a_soil_margin = 1;      // Distance of the crumbs from the center hole and outer edge
seed_soil = 42;         // Seed of the random distribution, keeps the shape reproducible (see README.md)

// Connection between LED holder and lid
a_stem_cone = 2;        // Protrusion of the 45° cone at the trunk foot beyond the trunk, also its depth in the countersink of the lid (see README.md)
h_stem_below = 6;       // Length of the trunk below the underside of the lid, carries the spring tongues (see README.md)
a_stem_gap = 0.1;       // Clearance of trunk and key in the lid hole per side (see README.md)
w_stem_key = 3;         // Width of the key
d_stem_key = 1.2;       // Protrusion of the key beyond the trunk

// Snap fit of the LED holder in the lid: spring tongues in the trunk wall below the lid, their noses catch the underside of the lid
N_stem_snap = 3;        // Number of spring tongues (see README.md)
w_stem_snap = 7;        // Width of a tongue (see README.md)
t_stem_snap = 1;        // Thickness of a tongue (see README.md)
d_stem_snap = 0.4;      // Protrusion of the nose beyond the trunk, overlap with the lid hole is d_stem_snap - a_stem_gap (see README.md)
h_stem_snap_flat = 0.4; // Height of the vertical flat between the 45° lead-in and the flat top face of the nose
a_stem_snap_slit = 0.5; // Width of the slits beside and behind the tongue, room for bending inward

// Bark texture on the visible trunk, only cut inward, r_trunk stays the outer radius
d_bark = 0.8;           // Largest depth of a furrow (see README.md)
w_bark = 2.4;            // Largest width of a furrow at the surface
l_bark = 8;             // Largest length of a furrow
a_bark = 2.5;            // Spacing of the furrow columns around the circumference
seed_bark = 7;          // Seed of the random distribution, keeps the shape reproducible (see README.md)

// Column
w_cable_slot = 5;       // Width of the cable slots
h_cable_slot = 5;       // Height of the cable slots and of the notches at the top (see README.md)
a_cable_slot_gap = 2;   // Distance between the cable slots and the LED area (see README.md)
a_column_gap = 0.3;     // Gap between the top of the column and the top plate of the tree, the tree stands on the trunk grooves (see README.md)

// Branches
w_light_channel = 6;    // Inner width of the light channels (see README.md)
a_channel_gap = 0.15;   // Clearance between light channel and tree per side (see README.md)

// Snap fit of the light channels: a vertical ridge on each side wall engages a groove in the leg of the tree
d_light_snap = 0.45;    // Protrusion of the ridges beyond the side walls, overlap with the legs is d_light_snap - a_channel_gap (see README.md)
w_light_snap_flat = 0.4;    // Width of the flat between the two 45° faces of a ridge
a_light_snap_edge = 1;  // Distance of the ridge center from the free inner edge of the side wall (see README.md)
a_light_snap_bottom = 10;   // Ridge-free height above the bottom of the light channel, where the floor stiffens the side walls (see README.md)
a_slot_cover = 4;       // Extension of the tree below the cable slots, reaches into the trunk grooves
a_trunk_gap = 0.15;     // Clearance of the branches in the trunk grooves per side (see README.md)
d_trunk_groove = 1;     // Depth of the trunk grooves at their edges
d_trunk_rib = 0.2;      // Overlap of the crush ribs on the groove bottoms with the branches, one rib in the middle of each groove (see README.md)
w_trunk_rib = 1.2;      // Base width of the crush ribs in the trunk grooves (see README.md)
c_trunk_rib = 0.5;      // Height of the lead-in at the upper end of the crush ribs in the trunk grooves

// Tip of the tree: snow cap or star
h_tip_recess = 2;       // How far the plug of the tip reaches into the opening of the top plate
a_tip_gap = 0.15;       // Clearance of the plug in the opening per side (see README.md)
d_tip_rib = 0.1;        // Overlap of the crush ribs on the plug with the opening, one rib in the middle of each side (see README.md)
w_tip_rib = 1.2;        // Base width of the crush ribs (see README.md)
c_tip_rib = 0.5;        // Height of the lead-in at the lower end of the crush ribs
tip_style = "star";    // Tip shown in assembly and section: snowcap or star (see README.md)

// Snow cap
h_snow = 11;            // Height of the dome above the top plate (see README.md)
h_snow_rim = 2;         // How far the flat rim reaches down below the top plate, like h_tip_recess (see README.md)
a_snow_gap = 0.15;      // Clearance between snow cap and tree per side (see README.md)

// Flat star with a pin, plugged into the hole of the snow cap
d_star = 33;            // Diameter across the tips before rounding (see README.md)
d_star_notch = 16.5;    // Diameter across the inner corners (see README.md)
h_star = 7;             // Thickness of the star (see README.md)
c_star = 1;             // 45° chamfer of the edges
r_star_tip = 1;         // Rounding of the tips
c_star_pin = 0.5;       // Chamfer at the end of the pin
l_star_pin = 6;         // How far the pin reaches into the snow cap (see README.md)
a_star_pin_gap = 0.15;  // Clearance of the pin in the snow cap per side and at the end (see README.md)
a_star_gap = 0.5;       // Smallest distance between star and snow (see README.md)

// Logo
txt_logo = "{kd}";      // Logo text
h_logo = 12;            // Font size
a_logo_depth = 0.6;     // Engraving depth in the floor
a_logo_slot = 1;        // Smallest distance of the logo on the pot floor from the floor slots of the ESP32 holder
h_logo_lid = 8;         // Font size on the underside of the lid
h_logo_tree = 6;        // Font size on the underside of the tree floor, below the front branch (see README.md)
h_logo_stem = 3;        // Font size on the trunk below the lid, between two spring tongues (see README.md)
a_logo_depth_stem = 0.4;    // Engraving depth in the trunk wall (see README.md)
// Extent of "{kd}" in Space Mono Bold per unit of font size, measured with textmetrics()
k_logo_length = 2.94;
k_logo_height = 1.41;

// Version, raised on the floor inside the pot
txt_version = "2026.3"; // <year>.<number>, also the git tag of the release (see README.md)
h_version = 5.5;         // Font size (see README.md)
a_version_height = 0.6; // Height of the text above the floor (see README.md)
a_version_gap = 0.75;   // Distance between text and ESP32 holder

// General
a_section = 1000;       // Edge length of the cuboid for the section view
epsilon = 0.01;         // Overlap for clean Boolean operations
$fn = 64;

// Allowed ranges
assert(N_corners >= 3 && N_corners <= 6, str("N_corners must be 3 to 6, is ", N_corners));
assert(N_tiers >= 3 && N_tiers <= 5, str("N_tiers must be 3 to 5, is ", N_tiers));
assert(tip_style == "snowcap" || tip_style == "star", str("tip_style must be snowcap or star, is ", tip_style));
assert(c_trunk_rib >= a_trunk_gap + d_trunk_rib && c_trunk_rib < a_slot_cover, "c_trunk_rib must be at least a_trunk_gap + d_trunk_rib (45° lead-in) and smaller than a_slot_cover");
assert(c_tip_rib >= a_tip_gap + d_tip_rib && c_tip_rib < h_tip_recess, "c_tip_rib must be at least a_tip_gap + d_tip_rib (45° lead-in) and smaller than h_tip_recess");
assert(h_snow_rim == h_tip_recess, "h_snow_rim must equal h_tip_recess, rim and plug stand on the same plane");
assert(d_star_notch < d_star, "d_star_notch must be smaller than d_star");
assert(c_star <= r_star_tip, "c_star must not be larger than r_star_tip");
assert(h_star > 2*c_star, "c_star too large for h_star");
assert(2*c_star_pin < 3*c_star, "c_star_pin too large for the pin");
assert(h_tip_recess + h_snow - l_star_pin - a_star_pin_gap >= a_wall_thick, "Hole in the snow cap too deep, decrease l_star_pin");

// ============================================================================
// Derived values, do not edit
// ============================================================================

// Lid
d_lid_nose = h_lid/3;   // Diameter of snap-fit nose and groove

// Pot
r_pot_bottom = d_pot_bottom/2;              // Outer radius at the bottom
r_pot_rim = d_pot_top/2;                    // Outer radius at the rim
r_pot_body = r_pot_rim - a_pot_rim;         // Outer radius at the upper end of the cone
z_pot_rim = h_pot - h_pot_rim;              // Start of the 45° transition
k_pot = (r_pot_body - r_pot_bottom) / z_pot_rim;    // Radius increase per mm of height
function r_pot(z) = r_pot_bottom + k_pot*z;         // Outer radius of the cone
r_pot_seat = r_pot_rim - a_wall_thick;      // Radius of the lid seat
d_lid = 2*(r_pot_seat - a_lid_gap);         // Diameter of the lid
z_lid_seat = h_pot - h_lid - h_lid_drop;    // Height of the lid seat in the pot

// Values of the selected board
esp_s3 = esp_board == "s3_mini";
w_esp = esp_s3 ? w_esp_s3 : w_esp_d1;
l_esp_min = esp_s3 ? l_esp_min_s3 : l_esp_min_d1;
l_esp_max = esp_s3 ? l_esp_max_s3 : l_esp_max_d1;
h_esp = esp_s3 ? h_esp_s3 : h_esp_d1;
l_esp_clamp = esp_s3 ? l_esp_clamp_s3 : l_esp_clamp_d1;
t_esp_spring = esp_s3 ? t_esp_spring_s3 : t_esp_spring_d1;
a_esp_spring_tip = esp_s3 ? a_esp_spring_tip_s3 : a_esp_spring_tip_d1;
assert(esp_board == "d1_mini" || esp_board == "s3_mini", str("esp_board must be d1_mini or s3_mini, is ", esp_board));

// Position of ESP32 and USB: board as close as possible to the pot wall
r_esp_free = r_pot(a_wall_thick) - a_wall_thick - a_esp_gap;    // usable radius at the floor
w_esp_holder = w_esp + 2*a_wall_thick;      // Outer width of the holder
l_esp_holder = l_esp_max + a_esp_spring_gap + t_esp_spring;    // Outer length of the holder, the rear wall carries only the spring leaf
y_usb_inner = sqrt(max(0, pow(r_esp_free, 2) - pow(w_esp_holder/2, 2)));    // Stop for the board
y_usb_face = y_usb_inner + a_usb_wall;      // vertical back wall of the USB niche
z_esp_top = a_wall_thick + h_esp_air + h_esp;   // Top side of the board
z_esp_holder_top = z_esp_top + h_usb/2;     // Top of the holder
z_usb = z_esp_top + h_usb/2;                // Center of the USB socket
z_usb_niche_top = z_usb + d_usb_plug/2;     // Top edge of the niche at the back wall
z_usb_chamfer = (r_pot_bottom - y_usb_face + z_usb_niche_top) / (1 - k_pot);    // End of the 45° chamfer
z_usb_body_lid = z_usb_niche_top + a_wall_thick + r_pot_seat - y_usb_inner;     // Top of the material around the niche at the edge of the lid seat

// Spring leaf: cantilever along x behind the board, hanging on the rear corner piece at -x, with a bump at its free end
// that pushes the board against the USB wall. Like the side tongues it starts on the build plate in a slot through the floor.
y_esp_rear = y_usb_inner - l_esp_max;       // Rear end of the pocket, room for the longest board
x_esp_corner = w_esp/2 - l_esp_clamp;       // Inner side of the rear corner pieces
y_spring_front = y_esp_rear - a_esp_spring_gap;     // Front side of the leaf
x_spring_tip = x_esp_corner - a_esp_spring_tip;     // Free end of the leaf
r_spring_bump = l_esp_max - l_esp_min + a_esp_preload + a_esp_spring_gap;   // Radius of the bump, also its protrusion
d_spring = r_spring_bump;                   // Largest bending at the bump, with the longest board plus the clearance
l_spring = x_spring_tip - r_spring_bump + x_esp_corner;     // Lever from the corner piece to the bump
y_spring_slot = y_spring_front - t_esp_spring - d_spring - a_esp_spring_gap;    // Rear end of the floor slot
z_spring_bump = z_esp_top - h_esp - 0.5;   // Lower end of the full bump, below it narrows at 45°, room for parts below the board
// Side tongues: thin walls with a nose at the top, free at their rear end, they hold the board down at any length
y_nose_rear = y_usb_inner - l_esp_min + a_esp_nose_inset;   // Free end of the tongues
y_nose_front = y_nose_rear + l_esp_nose;    // Fixed end of the tongues
x_nose_slot = w_esp/2 + a_wall_thin + a_esp_nose_slot;  // Outer side of the slot behind the tongues
r_esp_cavity = (r_pot(a_wall_thick) - a_wall_thick)*cos(180/fn_pot);    // Inner radius of the pot at the floor
y_press_hole = y_usb_inner - l_esp_min + d_press_hole/2;     // Push-out hole, below every board
// Logo on the underside of the pot: on the side away from the floor slots and the push-out hole,
// at least d_pot_bottom/6 from the center, and at least a_logo_slot away from the slots
y_floor_cut_min = min(y_spring_slot, y_press_hole - d_press_hole/2 - c_pot);   // Extent of slots and hole along y
y_floor_cut_max = max(y_nose_front, y_press_hole + d_press_hole/2 + c_pot);
h_logo_half = k_logo_height*h_logo/2;
y_logo_pot = y_floor_cut_min + y_floor_cut_max < 0
    ? max(d_pot_bottom/6, y_floor_cut_max + a_logo_slot + h_logo_half)
    : min(-d_pot_bottom/6, y_floor_cut_min - a_logo_slot - h_logo_half);

assert(k_pot >= 0 && k_pot < 1, str("Pot wall must be steeper than 45°, k_pot = ", k_pot));
assert(h_pot_rim >= a_pot_rim + h_lid + h_lid_drop, "h_pot_rim too small for 45° transition and lowered lid seat");
// The rear corners of the holder may reach into the pot wall and are cut off at its outer side,
// the root of the spring leaf in the corner piece and the board itself must stay clear of the wall
assert(norm([x_esp_corner + l_esp_clamp/2, l_esp_holder - y_usb_inner]) <= r_esp_cavity,
    "Root of the spring leaf reaches into the pot wall, increase d_pot_bottom");
assert(norm([w_esp/2, l_esp_max - y_usb_inner]) + a_esp_gap <= r_esp_cavity,
    "ESP32 board does not fit into the pot, increase d_pot_bottom");
assert(l_esp_min <= l_esp_max, "l_esp_min must not be larger than l_esp_max");
assert(1.5*t_esp_spring*d_spring/pow(l_spring, 2) <= 0.02,
    str("Spring leaf bends too much, strain = ", 1.5*t_esp_spring*d_spring/pow(l_spring, 2), ", decrease t_esp_spring or the length range"));
assert(a_esp_nose_slot >= a_esp_clamp/2, "Slot behind the side tongues too narrow for the noses to snap over the board, increase a_esp_nose_slot");
assert(z_esp_top + a_esp_clamp <= z_esp_holder_top, "Side noses do not fit below the top of the holder, decrease a_esp_clamp");
assert(1.5*a_wall_thin*a_esp_clamp/2/pow(l_esp_nose, 2) <= 0.02,
    str("Side tongues bend too much, strain = ", 1.5*a_wall_thin*a_esp_clamp/2/pow(l_esp_nose, 2), ", decrease a_esp_clamp or increase l_esp_nose"));
assert(l_spring >= x_esp_corner, "Bump of the spring leaf too large, decrease the length range of the board or l_esp_clamp");
assert(norm([x_spring_tip + a_esp_spring_gap, y_spring_slot]) <= r_esp_cavity, "Floor slot of the spring leaf reaches into the pot wall");
assert(norm([x_nose_slot, y_nose_rear - a_esp_nose_slot]) <= r_esp_cavity, "Floor slot of the side tongues reaches into the pot wall");
assert(y_nose_rear - a_esp_nose_slot >= y_esp_rear, "Side tongues reach behind the pocket, decrease a_esp_nose_inset");
assert(norm([k_logo_length*h_logo/2, abs(y_logo_pot) + h_logo_half]) <= r_pot_bottom - c_pot,
    str("Logo does not fit on the pot floor beside the floor slots, decrease h_logo, y_logo_pot = ", y_logo_pot));
assert(x_nose_slot < w_esp_holder/2, "Slot behind the side tongues cuts through the holder wall, decrease a_wall_thin or a_esp_nose_slot");
assert(y_usb_face < r_pot(z_usb), "USB back wall lies outside the pot wall");
assert(z_usb_chamfer < z_pot_rim, str("45° chamfer ends at z = ", z_usb_chamfer, ", above the rim at z = ", z_pot_rim));
assert(z_usb_body_lid <= z_lid_seat, str("USB niche reaches into the lid, increase h_pot, z_usb_body_lid = ", z_usb_body_lid, ", lid seat at z = ", z_lid_seat));

// Column
s_column = w_led + 2*a_wall_thin;                   // Width of one side face
r_column = s_column / (2*sin(180/N_corners));       // Radius across the corners
r_column_bore = r_column - a_wall_thin/cos(180/N_corners);  // Radius of the cavity
h_column = h_trunk + N_leds*l_led + h_cable_slot;   // Height above the lid

// Branches
a_column = r_column * cos(180/N_corners);   // Distance of the side face from the center
z_led = h_lid + h_trunk;                    // Start of the LED area above the underside of the lid
z_led_top = z_led + N_leds*l_led;           // End of the LED area
z_top = h_lid + h_column;                   // Underside of the top plate of the tree
z_column_top = z_top - a_column_gap;        // Top edge of the column
a_tree_rot = -90 - 180/N_corners;           // Rotation of column and tree, one branch points toward -y
z_tree_top = z_top + a_wall_thick;          // Top face of tree and light channels
z_trunk_top = z_led - a_cable_slot_gap - h_cable_slot;  // Top edge of the round trunk, start of the cable slots
z_tree_bottom = z_trunk_top - a_slot_cover;     // Underside of the tree
z_tree_floor = z_tree_bottom + a_wall_thick;    // Top face of the tree floor
z_channel_bottom = z_tree_floor + a_channel_gap;   // Underside of the light channels, which stand on the tree floor
y_light_inner = w_light_channel/2;          // half the inner width of the light channel
y_light_outer = y_light_inner + a_wall_thin;    // half the outer width of the light channel
y_leg_in = y_light_outer + a_channel_gap;      // Inner side of the leg
y_leg_out = y_leg_in + a_wall_thick;        // Outer side of the leg, half the cap width
x_tree_in = a_column + h_strip + a_strip_gap;             // Inner edge of the branches
r_trunk = sqrt(pow(x_tree_in - a_trunk_gap + d_trunk_groove, 2) + pow(y_leg_out + a_trunk_gap, 2));  // Radius of the trunk
z_lid_bottom = -h_lid_drop;                 // Underside of the lid, z = 0 is the height without the drop
z_stem_bottom = z_lid_bottom - h_stem_below;    // Lower end of the LED holder
r_lid_hole = r_trunk + a_stem_gap;          // Radius of the center hole in the lid
z_lid_top = h_lid - h_lid_drop;             // Top face of the lid, start of the visible trunk
z_stem_cone = z_lid_top - a_stem_cone;      // Lower end of the cone at the trunk foot and of the countersink
r_stem_cone = r_trunk + a_stem_cone;        // Radius of the cone at the top face of the lid
N_bark_columns = round(2*PI*r_trunk / a_bark);  // Number of furrow columns around the trunk

// Snap fit of the LED holder, heights in the coordinates of the holder
z_stem_snap_root = z_stem_bottom + a_wall_thin;     // Lower end of the tongues, below it a closed ring holds them
z_stem_snap_top = z_lid_bottom - a_stem_gap;        // Upper, free end of the tongues, flat top face of the noses below the lid
z_stem_snap_nose = z_stem_snap_top - d_stem_snap - h_stem_snap_flat;  // Lower end of the noses
l_stem_snap = (z_stem_snap_nose + z_stem_snap_top)/2 - z_stem_snap_root;  // Lever from the root to the middle of the nose
e_stem_snap = 1.5*t_stem_snap*(d_stem_snap - a_stem_gap)/pow(l_stem_snap, 2);  // Bending strain of the tongue while snapping in

assert(d_stem_snap > a_stem_gap, "d_stem_snap must be larger than a_stem_gap, otherwise the noses do not snap in");
assert(a_stem_snap_slit > d_stem_snap - a_stem_gap, "a_stem_snap_slit too small, the tongues cannot bend far enough");
assert(a_stem_cone > 0 && a_stem_cone <= h_lid - a_wall_thick, "a_stem_cone must be greater than 0 and leave at least a_wall_thick of the lid below the countersink");
assert(a_stem_cone > d_stem_key, "a_stem_cone must be larger than d_stem_key, the key must end inside the cone");
assert(z_stem_snap_nose - z_stem_snap_root >= 1, "h_stem_below too small for the spring tongues");
assert(e_stem_snap <= 0.025, str("Tongues bend too much while snapping in, strain = ", e_stem_snap, ", decrease t_stem_snap or d_stem_snap"));
assert(N_stem_snap*(w_stem_snap + 2*a_stem_snap_slit) + w_stem_key + 2*a_stem_snap_slit < 2*PI*(r_trunk - t_stem_snap - a_stem_snap_slit),
    "Too many or too wide tongues for the trunk");

// Logos on the tree floor and on the trunk below the lid
x_logo_tree = r_trunk + a_trunk_gap + 1 + k_logo_length*h_logo_tree/2;  // Center along the branch, 1 mm outside the trunk opening
z_logo_stem = (z_stem_snap_root + z_stem_snap_top)/2;   // Middle of the tongue height
// Free arc on the trunk between two neighboring tongue slits
l_logo_stem_gap = 2*PI*r_trunk/N_stem_snap - (w_stem_snap + 2*a_stem_snap_slit);
assert(k_logo_height*h_logo_tree <= 2*y_leg_out - 2, "h_logo_tree too large for the width of the branch");
assert(x_logo_tree + k_logo_length*h_logo_tree/2 <= d_tree/2 - 2, "h_logo_tree too large for the length of the branch");
assert(k_logo_length*h_logo_stem <= l_logo_stem_gap - 1, str("h_logo_stem too large for the gap between the tongues, free arc = ", l_logo_stem_gap));
assert(k_logo_height*h_logo_stem <= z_stem_snap_top - z_stem_snap_root, "h_logo_stem too large for the height of the tongues");
assert(a_logo_depth_stem < r_trunk - r_column_bore - a_wall_thin, "a_logo_depth_stem too deep for the trunk wall");

assert(z_tree_bottom > h_lid, str("Tree touches the pot rim, increase h_trunk, z_tree_bottom = ", z_tree_bottom));
assert(r_trunk - d_bark - r_column_bore >= a_wall_thick, str("Bark too deep for the trunk wall, decrease d_bark, remaining wall = ", r_trunk - d_bark - r_column_bore));

// Snap fit of the light channels
x_light_snap = x_tree_in + a_light_snap_edge;   // Center of the ridges along the branch
z_light_snap_bottom = z_channel_bottom + a_light_snap_bottom;  // Lower end of the ridges, they taper off at 45° below
z_light_snap_top = z_top - 2*a_wall_thick;      // Upper end of the ridges, below the cutout for the top plate

assert(d_light_snap > a_channel_gap, "d_light_snap must be larger than a_channel_gap, otherwise the light channels do not snap in");
assert(a_light_snap_edge >= d_light_snap + w_light_snap_flat/2, "a_light_snap_edge too small, the ridge reaches beyond the inner edge of the side wall");
assert(a_light_snap_edge + d_light_snap + w_light_snap_flat/2 + a_channel_gap < a_wall_thick + a_channel_gap, "a_light_snap_edge too large, the ridge reaches the cutout for the top plate");
assert(z_light_snap_bottom + d_light_snap < z_light_snap_top, "a_light_snap_bottom too large for the height of the tree");

// Fillets in the inner corners of the column at the lower cable slots
a_bore = a_column - a_wall_thin;            // Distance of the inner side faces from the center
a_bore_corner = 180 - 360/N_corners;        // Interior angle of the cavity corners
l_slot_fillet = a_bore*tan(180/N_corners) - w_cable_slot/2;     // From the corner to the slot edge
r_slot_fillet = l_slot_fillet*tan(a_bore_corner/2);             // Radius, the fillet ends at the slot edge
h_slot_fillet = 3*h_cable_slot;             // Full height, centered on the slot, 45° taper above and below

// Star
w_star_pin = 3*c_star;  // Width of the pin, chamfer, flat and chamfer are equally wide, as thick as the star

// Version, between ESP32 holder and pot wall
// The printed text has a hyphen instead of the dot, a dot that small does not print
txt_version_print = chr([for (c = txt_version) ord(c == "." ? "-" : c)]);
// Width and height of the text are upper estimates for Pathway Gothic One Regular, the hyphen is narrower than the digits
x_version = w_esp_holder/2 + a_version_gap;     // Side of the text facing the holder
w_version = h_version*(0.58*(len(txt_version_print) - 1) + 0.36);   // Width of the text
d_version = 1.02*h_version;                     // Height of the characters
assert(norm([x_version + d_version, w_version/2]) <= r_pot(a_wall_thick) - a_wall_thick,
    "txt_version does not fit next to the ESP32 holder, shorten it or decrease h_version");

// Push button, in the gap between two branches nearest to +y, the USB side, at least a_button_usb away from +y
function wrap180(a) = ((a % 360) + 540) % 360 - 180;    // Angle in [-180, 180)
button_gaps = [for (i = [0 : N_corners - 1]) wrap180(a_tree_rot + i*360/N_corners - 90)];  // Gaps between the branches, relative to +y
button_keys = [for (d = button_gaps) abs(d) - (d > 0 ? 1e-6 : 0)];  // On a tie the gap toward -x wins
d_button = [for (i = [0 : N_corners - 1]) if (button_keys[i] == min(button_keys)) button_gaps[i]][0];
a_button = 90 + (abs(d_button) >= a_button_usb ? d_button : d_button < 0 ? -a_button_usb : a_button_usb);  // Direction of the button
x_button_pocket = s_button/2 + a_button_gap;    // Half size of the pocket along the radius
y_button_pocket = (w_button_pins + t_button_pin)/2 + a_button_gap;  // Half width of the button with its pins, plus clearance
x_button_frame = x_button_pocket + t_button_stop; // Inner edge of the stop, from the center of the button
x_button_edge = x_button_pocket + a_button_edge;   // Half size of the pocket plus its distance from the lid edge
r_button = sqrt(pow(d_lid/2 - c_pot - a_wall_thin, 2) - pow(x_button_edge, 2)) - x_button_edge;  // Center of the button, the pocket stays inside the flat underside of the lid
r_button_hole = d_button_stem/2 + a_button_hole_gap;   // Radius of the hole in the lid
z_button_body_top = z_lid_seat - a_button_play;    // Top of the body when it rests on the holder, below the lid, so the lid needs no recess
z_button_base = z_button_body_top - h_button_body; // Top of the holder
z_button_top = z_button_body_top + h_button - h_button_body;   // Top of the stem
h_button_proud = z_button_top - z_lid_seat - h_lid;    // Height of the stem above the top face of the lid
a_lid_key = a_button + 180;                     // Key rib opposite the button

// Position of a point relative to the button: [along the radius from the button center, across]
function button_local(p) = [p[0]*cos(a_button) + p[1]*sin(a_button) - r_button, -p[0]*sin(a_button) + p[1]*cos(a_button)];
function button_global(l) = (r_button + l[0])*[cos(a_button), sin(a_button)] + l[1]*[-sin(a_button), cos(a_button)];

// Top of the material around the USB niche at the point p, -1 outside of it
function usb_body_top(p) = let(r = d_usb_plug/2 + a_wall_thick, dx = max(0, abs(p[0]) - (w_usb - h_usb)/2))
    dx > r || p[1] < y_usb_inner ? -1 : z_usb + (p[1] - y_usb_inner) + sqrt(r*r - dx*dx);
// Outline of the pins with room for solder joints and wires, in coordinates of the button
a_button_pin_room = t_button_pin/2 + a_button_solder;
button_pin_room = [for (x = [-1, 1], y = [-1, 1], dx = [-1, 1], dy = [-1, 1])
    [x*l_button_pins/2 + dx*a_button_pin_room, y*w_button_pins/2 + dy*a_button_pin_room]];
z_button_pin_end = z_button_base - l_button_pin - a_button_solder;  // Lowest point of pins and solder joints

assert(a_button_usb >= 0 && a_button_usb <= 45, "a_button_usb must be 0 to 45, the snap-fit noses of the lid are at ±y");
assert(len([for (l = button_pin_room) if (usb_body_top(button_global(l)) >= z_button_pin_end) l]) == 0,
    str("Pins of the push button run into the material around the USB niche, increase a_button_usb, a_button = ", a_button));
assert(z_button_pin_end > a_wall_thick + h_esp_air + h_esp + h_usb, "Pins of the push button reach down to the ESP32");
assert(h_button_proud > 0, str("Stem of the push button does not reach above the lid, h_button_proud = ", h_button_proud));
assert(norm([r_button + x_button_pocket, y_button_pocket]) + a_wall_thin <= r_pot(min(z_button_base, z_pot_rim)),
    "Button pocket cuts through the pot wall, increase a_button_edge");
assert(w_button_web > 0 && w_button_web <= s_button, "w_button_web must be greater than 0 and at most s_button, the rib must not stick out beside the body");
assert(w_button_web/2 + a_button_guide >= y_button_pocket, "a_button_guide too small, the pins do not fit between the rib and its guides");
assert(c_button_hole < h_lid/2, "c_button_hole must be smaller than half the lid thickness");
assert(d_lid_key > a_lid_gap + a_lid_key_gap, "d_lid_key too small, the key rib does not reach the lid");

// Crush ribs on the edge of the lid
function lid_rib_angle(i) = a_lid_rib + i*360/N_lid_rib;
function angle_dist(a, b) = abs(wrap180(a - b));
a_lid_rib_half = (w_lid_rib/2 + a_wall_thin)/r_pot_seat*180/PI;     // Half angle of a rib plus a margin of a_wall_thin
a_lid_nose_half = (l_lid_nose/2 + a_lid_nose_gap)/r_pot_seat*180/PI;  // Half angle of a groove for the snap-fit noses
a_lid_key_half = (w_lid_key/2 + a_lid_key_gap)/r_pot_seat*180/PI;     // Half angle of the notch for the key rib
z_lid_rib = c_pot + a_lid_gap + d_lid_rib;  // Upper end of the 45° lead-in, which continues the bottom chamfer of the lid
assert(z_lid_rib < h_lid/2, "Lead-in of the crush ribs reaches the snap-fit grooves, decrease d_lid_rib or a_lid_gap");
assert(len([for (i = [0 : N_lid_rib - 1], a = [90, 270]) if (angle_dist(lid_rib_angle(i), a) < a_lid_rib_half + a_lid_nose_half) i]) == 0,
    "Crush ribs of the lid run into the grooves of the snap-fit noses, change a_lid_rib or N_lid_rib");
assert(len([for (i = [0 : N_lid_rib - 1]) if (angle_dist(lid_rib_angle(i), a_lid_key) < a_lid_rib_half + a_lid_key_half) i]) == 0,
    str("Crush ribs of the lid run into the notch for the key rib, change a_lid_rib or N_lid_rib, a_lid_key = ", a_lid_key));

// Crush ribs on the pot wall at the lid seat, same profile and overlap as those of the lid, offset from them
function pot_rib_angle(i) = a_pot_rib + i*360/N_pot_rib;
z_pot_rib = z_lid_seat + h_lid - a_lid_gap - d_lid_rib;   // Lower end of the 45° lead-in at the top of the ribs
assert(len([for (i = [0 : N_pot_rib - 1], a = [90, 270]) if (angle_dist(pot_rib_angle(i), a) < a_lid_rib_half + a_lid_nose_half) i]) == 0,
    "Crush ribs of the pot run into the snap-fit noses, change a_pot_rib or N_pot_rib");
assert(len([for (i = [0 : N_pot_rib - 1]) if (angle_dist(pot_rib_angle(i), a_lid_key) < a_lid_rib_half + a_lid_key_half) i]) == 0,
    str("Crush ribs of the pot run into the key rib, change a_pot_rib or N_pot_rib, a_lid_key = ", a_lid_key));
assert(len([for (i = [0 : N_pot_rib - 1], j = [0 : N_lid_rib - 1]) if (angle_dist(pot_rib_angle(i), lid_rib_angle(j)) < 2*a_lid_rib_half) i]) == 0,
    "Crush ribs of the pot meet the crush ribs of the lid, change a_pot_rib or N_pot_rib");

// Logo
y_logo_lid = (r_lid_hole + d_lid/2 - c_pot) / 2;   // Midway between center hole and chamfer
