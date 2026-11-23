# LED Signal Xmas Tree

Ein parametrischer LED-Weihnachtsbaum zum 3D-Druck, konstruiert in OpenSCAD. LED-Streifen auf einer hohlen Säule leuchten durch transluzente Lichtkanäle in den Ästen. Die Elektronik sitzt in einer Box im Sockel.

Die Firmware für den ESP32 ist das separate Projekt [led_signal_basis](https://github.com/Theannor/led_signal_basis).

![Gerendertes Modell des LED-Weihnachtsbaums auf der Box](images/xmas_tree.png)

> **Status:** Das Modell ist noch nicht probegedruckt. Passungen, Klebespalte und Lichtwirkung sind nur am Rechner geprüft.

## Eckdaten der Standardkonfiguration

| Eigenschaft | Wert |
|---|---|
| Ecken und Äste | 4 |
| Astreihen | 4 |
| LEDs | 20 (5 je Seite) |
| Baumbreite | 100 mm |
| Gesamthöhe | rund 182 mm |
| Blumentopf | Ø 68 mm unten, Ø 84 mm am Rand, 50 mm hoch |

## Material

- 1 × ESP32 D1 mini
- Adressierbarer LED-Streifen, 10 mm breit, 16 mm LED-Abstand, bis 2 mm hoch. Benötigt werden `N_corners × N_leds` LEDs.
- Filament in Braun, Grün, Gelb und transluzent
- Kleber für Lichtkanäle und Spitze
- Kabel für die Verbindung der Streifen und zum ESP32

## Druckteile

| Teil | `build_mode` | Anzahl | Filament | Druckhinweis |
|---|---|---:|---|---|
| Box | `box` | 1 | Hellbraun | Boden auf dem Bett |
| Deckel (Erde) | `lid` | 1 | Dunkelbraun | Glatte Unterseite auf dem Bett, Krümel oben |
| LED-Halter | `stem` | 1 | Braun | Flansch auf dem Bett, dünne 0,8-mm-Säule |
| Baum | `tree` | 1 | Grün | Aufrecht auf dem geschlossenen Boden, die Deckplatte wird als Brücke gedruckt |
| Lichtkanal | `light_channel` | `N_corners` | Transluzent | Aufrecht auf dem geschlossenen Boden, die Kappe oben wird als Brücke gedruckt |
| Spitze | `topper` | 1 | Gelb | Aufrecht, ohne Stützen |

## Aufbau

- **Box:** Blumentopf mit Rand, nimmt den ESP32 in einem Halter auf. Die USB-Buchse liegt in einer Nische mit vertikaler Rückwand, deren Decke mit 45° in die Topfwand ausläuft. Ein Loch im Boden dient zum Herausdrücken der Platine.
- **Deckel:** sitzt abgesenkt im Topf, rastet mit Nasen ein und trägt oben eine Krümelstruktur als Blumenerde. Ein Mittelloch mit Kerbe nimmt den LED-Halter auf.
- **LED-Halter:** eigenes Druckteil aus Flansch, Passfeder, Stamm und Säule. Er wird von unten durch den Deckel gesteckt, der Flansch dient als Anschlag und Klebefläche, die Passfeder legt die Drehlage fest.
- **Säule:** regelmäßiges Vieleck mit 3 bis 6 Ecken, hohl für die Kabel. Jede Seitenfläche trägt einen LED-Streifen und hat darunter einen Kabelschlitz und darüber eine Kerbe.
- **Stamm:** Der untere Teil der Säule ist rund. Seine Nuten nehmen die Äste auf und zentrieren den Baum.
- **Baum:** ein Teil aus Winkelstücken mit gemeinsamer Deckplatte, geschlossenem Boden und runden Hohlkehlen zwischen den Ästen. Zungen des Bodens greifen in die Stammnuten. Er hängt auf der Säule und hat 3 bis 5 Astreihen mit höchstens 45° Überhang.
- **Lichtkanäle:** U-Profile mit dünnem Boden direkt vor den LED-Streifen, die zwischen die Schenkel des Baumes geklebt werden und unten bündig auf dem Baumboden stehen.
- **Spitze:** Fuß, Kugel und schlanke Spitze. Der Fuß sitzt in einer Vertiefung der Deckplatte.

## STL exportieren

```bash
./generator.sh              # alle Teile nach stl/
./generator.sh ~/druck      # anderes Zielverzeichnis
```

Ein einzelnes Teil oder eine Vorschau:

```bash
openscad -o tree.stl -D 'build_mode="tree"' build.scad
openscad -o preview.png --imgsize=1024,1024 -D 'build_mode="all"' build.scad
openscad -o section.png --imgsize=1024,1024 -D 'build_mode="section"' build.scad
```

Der Modus `section` zeigt die Baugruppe in der y-z-Ebene aufgeschnitten. Er ist kein Druckteil und wird deshalb nicht von `generator.sh` exportiert.

Die Farben der Ansichten `all` und `section` sind nur in der OpenSCAD-Vorschau (F5) sichtbar.

## Wichtige Parameter

Alle Maße stehen in Millimetern in `defines.scad`.

| Parameter | Bedeutung |
|---|---|
| `N_corners` | Ecken und Äste des Baumes (3 bis 6) |
| `N_tiers` | Astreihen (3 bis 5) |
| `N_leds` | LEDs je Säulenseite |
| `w_led`, `l_led`, `h_strip` | Breite, LED-Abstand und Höhe des Streifens |
| `d_pot_bottom`, `d_pot_top`, `h_pot` | Durchmesser unten und am Rand, Höhe des Topfs |
| `h_pot_rim`, `a_pot_rim` | Höhe und Überstand des Topfrands |
| `h_lid_drop` | Absenkung des Deckels unter die Topfoberkante |
| `N_soil`, `d_soil`, `h_soil`, `seed_soil` | Anzahl, Größe, Höhe und Verteilung der Erdkrümel |
| `h_stem_flange`, `a_stem_flange`, `a_stem_gap` | Flansch des LED-Halters und Spiel im Deckelloch |
| `d_tree` | Baumbreite an der untersten Reihe |
| `h_trunk` | Höhe des Stamms unter den LEDs |
| `w_light_channel` | Innenbreite der Lichtkanäle |
| `d_topper_ball` | Durchmesser der Kugel an der Spitze |
| `a_glue_gap`, `a_trunk_gap`, `a_topper_gap` | Spiel an Klebestellen, Stammnuten und Spitze |

## Montage

1. ESP32 in den Halter der Box drücken, die USB-Buchse zeigt zur Öffnung.
2. LED-Streifen auf die Seitenflächen der Säule kleben und die Kabel durch Schlitze und Kerben ins Innere führen.
3. LED-Halter von unten durch den Deckel stecken, die Passfeder in die Kerbe führen und den Flansch von unten ankleben.
4. Deckel in die Box einrasten.
5. Lichtkanäle von außen zwischen die Schenkel des Baumes schieben und kleben.
6. Baum von oben über die Säule senken, sodass die Äste in die Nuten des Stamms greifen.
7. Spitze in die Vertiefung der Deckplatte kleben.

## Lizenz

Dieses Projekt steht unter der
[CERN Open Hardware Licence Version 2 – Strongly Reciprocal](LICENSE) (CERN-OHL-S-2.0).

Die enthaltene Schrift *Space Mono* steht unter der
[SIL Open Font License 1.1](fonts/Space_Mono/OFL.txt).
