#!/bin/bash
# Exports all printed parts as STL
# Usage: ./generator.sh [target_directory]   (default: stl/ in the project)

set -euo pipefail

TARGET_DIR="$(realpath -m "${1:-$(dirname "${BASH_SOURCE[0]}")/stl}")"
PARTS=(box lid stem tree light_channel topper snowcap star)

cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p "$TARGET_DIR"

for part in "${PARTS[@]}"; do
    echo "Exporting $part ..."
    tmp="$TARGET_DIR/$part.tmp.stl"
    # OpenSCAD does not always report failed asserts through the exit code
    if ! log=$(openscad -o "$tmp" -D "build_mode=\"$part\"" build.scad 2>&1) \
        || grep -qE 'ERROR|WARNING' <<< "$log" || [ ! -s "$tmp" ]; then
        rm -f "$tmp"
        echo "Error exporting $part:" >&2
        echo "$log" >&2
        exit 1
    fi
    mv "$tmp" "$TARGET_DIR/$part.stl"
done

echo "Done: ${#PARTS[@]} parts in $TARGET_DIR"
