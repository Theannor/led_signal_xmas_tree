#!/bin/bash
# Exports all printed parts as STL
# Usage: ./generator.sh [target_directory]   (default: stl/ in the project)

set -euo pipefail

TARGET_DIR="$(realpath -m "${1:-$(dirname "${BASH_SOURCE[0]}")/stl}")"
PARTS=(box lid stem tree light_channel topper snowcap star)

# Readable part names for the output
declare -A NAMES=(
    [box]="Flower pot"
    [lid]="Lid"
    [stem]="LED holder"
    [tree]="Tree"
    [light_channel]="Light channel"
    [topper]="Topper"
    [snowcap]="Snow cap"
    [star]="Star"
)

cd "$(dirname "${BASH_SOURCE[0]}")"
mkdir -p "$TARGET_DIR"

# Colors only in a terminal
if [ -t 1 ]; then
    BOLD=$'\e[1m'; DIM=$'\e[2m'; RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; RESET=$'\e[0m'
    CLEAR=$'\r\e[K'
else
    BOLD=""; DIM=""; RED=""; GREEN=""; YELLOW=""; RESET=""; CLEAR=""
fi

# Triangle count and bounding box of an ASCII STL: "triangles x y z"
stl_info() {
    awk '
        /facet normal/ { n++ }
        $1 == "vertex" {
            for (i = 1; i <= 3; i++) {
                v = $(i + 1)
                if (!init || v < lo[i]) lo[i] = v
                if (!init || v > hi[i]) hi[i] = v
            }
            init = 1
        }
        END { printf "%d %.1f %.1f %.1f", n, hi[1] - lo[1], hi[2] - lo[2], hi[3] - lo[3] }
    ' "$1"
}

# Thousands separator for counts: 12345 -> 12 345
fmt_count() {
    sed -E ':a; s/([0-9])([0-9]{3})($| )/\1 \2\3/; ta' <<< "$1"
}

# Duration in seconds as "12s" or "1m 05s"
fmt_time() {
    local s=$1
    if [ "$s" -ge 60 ]; then printf "%dm %02ds" $((s / 60)) $((s % 60)); else printf "%ds" "$s"; fi
}

N=${#PARTS[@]}
START_ALL=$SECONDS

echo
echo "  ${BOLD}🎄 LED Christmas tree – STL export${RESET}"
echo "  ${DIM}Target: $TARGET_DIR${RESET}"
echo

i=0
TOTAL_TRIS=0
for part in "${PARTS[@]}"; do
    i=$((i + 1))
    name="${NAMES[$part]:-$part}"
    label=$(printf "%-14s" "$name")
    # Progress note, overwritten by the result line, only in a terminal
    [ -n "$CLEAR" ] && printf "  ${DIM}[%d/%d]${RESET} %s ${YELLOW}rendering …${RESET}" "$i" "$N" "$label"

    start=$SECONDS
    tmp="$TARGET_DIR/$part.tmp.stl"
    # OpenSCAD does not always report failed asserts through the exit code
    if ! log=$(openscad -o "$tmp" -D "build_mode=\"$part\"" build.scad 2>&1) \
        || grep -qE 'ERROR|WARNING' <<< "$log" || [ ! -s "$tmp" ]; then
        rm -f "$tmp"
        printf "${CLEAR}  ${DIM}[%d/%d]${RESET} %s ${RED}✗ failed${RESET}\n\n" "$i" "$N" "$label"
        # Only the relevant messages, the full log if there are none
        msgs=$(grep -E 'ERROR|WARNING' <<< "$log" || true)
        sed 's/^/    /' <<< "${msgs:-$log}" >&2
        echo
        exit 1
    fi
    mv "$tmp" "$TARGET_DIR/$part.stl"

    size=$(du -h "$TARGET_DIR/$part.stl" | cut -f1)
    read -r tris dx dy dz <<< "$(stl_info "$TARGET_DIR/$part.stl")"
    verts=$(awk '/Vertices:/ { print $2 }' <<< "$log")
    dims=$(printf "%5s × %5s × %5s mm" "$dx" "$dy" "$dz")
    printf "${CLEAR}  ${DIM}[%d/%d]${RESET} %s ${GREEN}✓${RESET} ${DIM}%-7s %5s${RESET}  %9s △ %8s ◦  %s  ${DIM}%s${RESET}\n" \
        "$i" "$N" "$label" "$(fmt_time $((SECONDS - start)))" "$size" \
        "$(fmt_count "$tris")" "$(fmt_count "${verts:-?}")" "$dims" "$part.stl"
    # Not a closed solid, slicers may have trouble with it
    if grep -qE 'Simple:[[:space:]]+no' <<< "$log"; then
        echo "        ${YELLOW}⚠ not manifold (Simple: no)${RESET}"
    fi
    TOTAL_TRIS=$((TOTAL_TRIS + tris))
done

echo
echo "  ${GREEN}${BOLD}Done${RESET} – $N parts, $(fmt_count "$TOTAL_TRIS") triangles in $(fmt_time $((SECONDS - START_ALL)))"
echo "  ${DIM}△ triangles   ◦ vertices   size = bounding box in print position${RESET}"
echo
