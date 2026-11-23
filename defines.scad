// SPDX-FileCopyrightText: 2026 Karl Schulze
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Gemeinsame Parameter, Einbindung mit: include <defines.scad>
// Alle Längen in mm

// LED-Streifen
w_led = 10;         // Breite des LED-Streifens
l_led = 16;         // Länge einer LED im Streifen
N_leds = 6;         // Anzahl der LEDs pro Seite der Säule

// Baum
N_corners = 4;      // Anzahl der Ecken des Baumes (3 bis 6)
h_trunk = 10;       // Höhe des Baumstamms unter den LEDs

// Wände
a_wall_thick = 2;   // normale Wände
a_wall_thin = 0.8;  // dünne Wände

// Blumentopf für ESP32 D1 mini
d_pot_bottom = 68;  // Außendurchmesser unten
d_pot_top = 84;     // größter Außendurchmesser, am Rand
h_pot = 50;         // Gesamthöhe
h_pot_rim = 10;     // Höhe des Rands inklusive 45°-Ansatz
a_pot_rim = 2;      // Überstand des Rands über den Kegel
c_pot = 0.6;        // Fase oben und unten
fn_pot = 96;        // Segmente von Topf und Deckel
a_esp_gap = 0.5;    // Mindestluft der Halterecken zur Innenwand

// ESP32 D1 mini
w_esp = 31.7;           // Breite der Platine
l_esp = 39.5;           // Länge der Platine
h_esp = 1.2;            // Dicke der Platine
h_esp_air = 3;          // Luft unter der Platine
a_esp_overlap = 1.4;    // Auflagebreite der Platine, beide Seiten zusammen
l_esp_clamp = 5;        // Länge der Halterstücke an den Ecken
a_esp_clamp = 0.5;      // Überstand der Klemmung

// USB-Buchse
w_usb = 9.4;            // Breite der Öffnung
h_usb = 3.8;            // Höhe der Öffnung
a_usb_wall = 1.6;       // Restwand an der Buchse
d_usb_plug = 10;        // Höhe der Vertiefung für den Stecker
d_press_hole = 4;       // Loch im Boden zum Herausdrücken der Platine

// Deckel
h_lid = 4;              // Dicke des Deckels, liegt bündig in der Box
a_lid_gap = 0.3;        // Spiel zwischen Deckel und Box je Seite
d_lid_nose = h_lid/3;   // Durchmesser von Rastnase und Nut
l_lid_nose = 7;         // Länge der Rastnase
a_lid_nose_gap = 0.2;   // Spiel der Rastnase in ihrer Nut je Seite, sichert gegen Verdrehen
h_lid_drop = 3;         // Absenkung der Deckeloberseite unter die Topfoberkante

// Erd-Struktur auf dem Deckel
N_soil = 600;         // Anzahl der Krümel
d_soil = 3;             // größter Fußdurchmesser eines Krümels
h_soil = 0.8;           // größte Höhe eines Krümels
a_soil_margin = 1;      // Abstand der Krümel zu Mittelloch und Außenkante
seed_soil = 42;         // Startwert der Zufallsverteilung, hält die Form reproduzierbar

// Verbindung von LED-Halter und Deckel
h_stem_flange = 2;      // Dicke des Flansches unter dem Deckel
a_stem_flange = 3;      // Überstand des Flansches über den Stamm
a_stem_gap = 0.15;      // Spiel von Stamm und Passfeder im Deckelloch je Seite
w_stem_key = 3;         // Breite der Passfeder
d_stem_key = 1.2;       // Überstand der Passfeder über den Stamm

// Topf (berechnet)
r_pot_bottom = d_pot_bottom/2;              // Außenradius unten
r_pot_rim = d_pot_top/2;                    // Außenradius am Rand
r_pot_body = r_pot_rim - a_pot_rim;         // Außenradius am oberen Ende des Kegels
z_pot_rim = h_pot - h_pot_rim;              // Beginn des 45°-Ansatzes
k_pot = (r_pot_body - r_pot_bottom) / z_pot_rim;    // Radiuszunahme je mm Höhe
function r_pot(z) = r_pot_bottom + k_pot*z;         // Außenradius des Kegels
r_pot_seat = r_pot_rim - a_wall_thick;      // Radius des Deckelsitzes
d_lid = 2*(r_pot_seat - a_lid_gap);         // Durchmesser des Deckels
z_lid_seat = h_pot - h_lid - h_lid_drop;    // Höhe des Deckelsitzes im Topf

// Lage von ESP32 und USB (berechnet): Platine so nah wie möglich an die Topfwand
r_esp_free = r_pot(a_wall_thick) - a_wall_thick - a_esp_gap;    // nutzbarer Radius am Boden
w_esp_holder = w_esp + 2*a_wall_thick;      // Außenbreite des Halters
l_esp_holder = l_esp + a_wall_thick;        // Außenlänge des Halters
y_usb_inner = sqrt(max(0, pow(r_esp_free, 2) - pow(w_esp_holder/2, 2)));    // Anschlag der Platine
y_usb_face = y_usb_inner + a_usb_wall;      // vertikale Rückwand der USB-Nische
z_usb = a_wall_thick + h_esp_air + h_esp + h_usb/2;     // Mitte der USB-Buchse
z_usb_niche_top = z_usb + d_usb_plug/2;     // Oberkante der Nische an der Rückwand
z_usb_chamfer = (r_pot_bottom - y_usb_face + z_usb_niche_top) / (1 - k_pot);    // Ende der 45°-Fase

assert(k_pot >= 0 && k_pot < 1, str("Topfwand muss steiler als 45° sein, k_pot = ", k_pot));
assert(h_pot_rim >= a_pot_rim + h_lid + h_lid_drop, "h_pot_rim zu klein für 45°-Ansatz und abgesenkten Deckelsitz");
assert(2*y_usb_inner >= l_esp_holder, str("ESP32-Halter passt nicht in den Topfboden, d_pot_bottom vergrößern"));
assert(y_usb_face < r_pot(z_usb), "USB-Rückwand liegt außerhalb der Topfwand");
assert(z_usb_chamfer < z_pot_rim, str("45°-Fase endet bei z = ", z_usb_chamfer, ", über dem Rand bei z = ", z_pot_rim));

// Säule (berechnet)
s_column = w_led + 2*a_wall_thin;                   // Breite einer Seitenfläche
r_column = s_column / (2*sin(180/N_corners));       // Radius über die Ecken
r_column_bore = r_column - a_wall_thin/cos(180/N_corners);  // Radius des Innenraums
h_column = h_trunk + N_leds*l_led + a_wall_thick;   // Höhe über dem Deckel
w_cable_slot = w_led - 2;   // Breite der Kabelschlitze
h_cable_slot = 2;           // Höhe der Kabelschlitze

// Äste
d_tree = 100;           // Durchmesser des Baumes an der untersten Ebene
N_tiers = 5;            // Anzahl der Astreihen (3 bis 5)
r_tree_round = 2;       // Rundung der Silhouette
fn_fillet = 144;        // Segmente je Vollkreis der Hohlkehlen
w_light_channel = 6;    // Innenbreite der Lichtkanäle
h_strip = 2;            // Höhe des LED-Streifens, Abstand der Äste zur Säule
a_glue_gap = 0.1;       // Klebespalt zwischen Lichtkanal und Baum
a_slot_cover = 4;       // Überstand des Baumes unter den Kabelschlitzen, taucht in die Stammnuten
a_trunk_gap = 0.15;     // Spiel der Äste in den Stammnuten je Seite
d_trunk_groove = 1;     // Tiefe der Stammnuten an ihren Kanten
a_strip_gap = 0.3;      // Luft zwischen LED-Streifen und Baum beim Aufschieben

// Spitze
h_topper_base = 6;      // Höhe des Fußes
d_topper_ball = 11;     // Durchmesser der Kugel
d_topper_neck = 5;      // Durchmesser des Halses
h_topper_spike = 22;    // Höhe der Spitze über der Kugel
h_topper_recess = 1;    // Tiefe der Vertiefung für die Spitze in der Deckplatte
a_topper_gap = 0.15;    // Spiel der Spitze in der Vertiefung je Seite

// Erlaubte Bereiche
assert(N_corners >= 3 && N_corners <= 6, str("N_corners muss 3 bis 6 sein, ist ", N_corners));
assert(N_tiers >= 3 && N_tiers <= 5, str("N_tiers muss 3 bis 5 sein, ist ", N_tiers));

// Äste (berechnet)
a_column = r_column * cos(180/N_corners);   // Abstand der Seitenfläche zur Mitte
z_led = h_lid + h_trunk;                    // Beginn des LED-Bereichs über der Deckelunterseite
z_led_top = z_led + N_leds*l_led;           // Ende des LED-Bereichs
z_top = h_lid + h_column;                   // Oberkante der Säule
a_tree_rot = -90 - 180/N_corners;           // Drehung von Säule und Baum, ein Ast zeigt nach -y
z_tree_top = z_top + a_wall_thick;          // Oberseite von Baum und Lichtkanälen
z_tree_bottom = z_led - h_cable_slot - a_slot_cover;    // Unterseite des Baumes
z_tree_floor = z_tree_bottom + a_wall_thick;    // Oberseite des Baumbodens
z_channel_bottom = z_tree_floor + a_glue_gap;   // Unterseite der Lichtkanäle, stehen auf dem Baumboden
y_light_inner = w_light_channel/2;          // halbe Innenbreite des Lichtkanals
y_light_outer = y_light_inner + a_wall_thin;    // halbe Außenbreite des Lichtkanals
y_leg_in = y_light_outer + a_glue_gap;      // Innenseite des Schenkels
y_leg_out = y_leg_in + a_wall_thick;        // Außenseite des Schenkels, halbe Kappenbreite
x_tree_in = a_column + h_strip + a_strip_gap;             // Innenkante der Äste
z_trunk_top = z_led - h_cable_slot;         // Oberkante des runden Stamms
r_trunk = sqrt(pow(x_tree_in - a_trunk_gap + d_trunk_groove, 2) + pow(y_leg_out + a_trunk_gap, 2));  // Radius des Stamms
z_stem_bottom = -h_lid_drop - h_stem_flange;    // Unterseite des Flansches, z = 0 ist die Höhe ohne Absenkung
r_stem_flange = r_trunk + a_stem_flange;    // Außenradius des Flansches
r_lid_hole = r_trunk + a_stem_gap;          // Radius des Mittellochs im Deckel

// Logo
txt_logo = "{kd}";      // Text des Logos
h_logo = 12;            // Schriftgröße
a_logo_depth = 0.6;     // Gravurtiefe im Boden
h_logo_lid = 8;         // Schriftgröße auf der Deckelunterseite
y_logo_lid = (r_stem_flange + d_lid/2 - c_pot) / 2;   // Mitte zwischen Flansch und Fase

// Allgemein
a_section = 1000;       // Kantenlänge des Quaders für die Schnittansicht
epsilon = 0.01;         // Überlappung für saubere Boolesche Operationen
$fn = 64;
