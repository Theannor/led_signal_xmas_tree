# Projekt

LED-Weihnachtsbaum in OpenSCAD. Aufbau, Teile, Druck und Montage: siehe [README.md](README.md).

## Stack
- OpenSCAD 2021.01, keine externen Bibliotheken

## Konventionen
- Alle Maße in mm als benannte Parameter in `defines.scad`
- Dateien per `include` einbinden, nicht per `use`, sonst wirken `-D`-Parameter nicht in den Teilen
- Jedes Bauteil ist ein eigenes Modul
- Jedes neue Teil bekommt in `build.scad` einen eigenen `build_mode` (Druckposition), einen Eintrag in `generator.sh` und wird in `assembly()` eingebaut
- Logo `{kd}` in Space Mono Bold, Font liegt in `fonts/`

## Randbedingungen
- `N_corners` 3–6 und `N_tiers` 3–5 müssen immer funktionieren
- Ein Ast zeigt immer nach -y (`a_tree_rot`)
- Alle Teile drucken aufrecht auf ebener Unterseite, Überhänge höchstens 45°, außer kurzen Brücken
- Der Baum muss sich von oben über Säule und LED-Streifen schieben lassen

## Commands
- Alle STL: `./generator.sh`
- Einzelteil: `openscad -o out.stl -D 'build_mode="<teil>"' build.scad`
- Vorschau: `openscad -o preview.png --imgsize=1024,1024 -D 'build_mode="<teil>"' build.scad`

## Workflow
- Kein git push
- Vor Designentscheidungen und unklaren Maßen nachfragen
