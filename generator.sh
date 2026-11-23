#!/bin/bash
# Exportiert alle Druckteile als STL
# Aufruf: ./generator.sh [Zielverzeichnis]   (Standard: stl/ im Projekt)

set -euo pipefail

TARGET_DIR="$(realpath -m "${1:-$(dirname "${BASH_SOURCE[0]}")/stl}")"
PARTS=(box lid stem tree light_channel topper)

cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p "$TARGET_DIR"

for part in "${PARTS[@]}"; do
    echo "Exportiere $part ..."
    tmp="$TARGET_DIR/$part.tmp.stl"
    # OpenSCAD meldet fehlgeschlagene asserts nicht immer über den Exit-Code
    if ! log=$(openscad -o "$tmp" -D "build_mode=\"$part\"" build.scad 2>&1) \
        || grep -qE 'ERROR|WARNING' <<< "$log" || [ ! -s "$tmp" ]; then
        rm -f "$tmp"
        echo "Fehler beim Export von $part:" >&2
        echo "$log" >&2
        exit 1
    fi
    mv "$tmp" "$TARGET_DIR/$part.stl"
done

echo "Fertig: ${#PARTS[@]} Teile in $TARGET_DIR"
