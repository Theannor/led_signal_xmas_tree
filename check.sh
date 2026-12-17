#!/bin/bash
# SPDX-FileCopyrightText: 2026 Karl Schulze
# SPDX-License-Identifier: CERN-OHL-S-2.0
# Validates the model: project consistency, all parts, parameter range, asserts
# Usage: ./check.sh [--compare] [-j jobs]
#   --compare   also report which parts differ geometrically from git HEAD
#   -j jobs     number of parallel OpenSCAD runs (default: all CPU cores)
# Exit code: 0 if all checks passed, 1 otherwise

set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

PARTS=(pot_d1_mini pot_s3_mini lid stem tree light_channel snowcap snowcap_hole star)
# Parts only shown in the assembly views, not printed
NON_PRINTED=(button)
VIEWS=(all section)
CORNERS=(3 4 5 6)
TIERS=(3 4 5)
# Parts whose shape depends on N_corners only, and on N_corners and N_tiers
CORNER_PARTS=(pot_d1_mini pot_s3_mini lid stem)
GRID_PARTS=(tree light_channel snowcap snowcap_hole star)

COMPARE=0
MAX_JOBS=$(nproc)
while [ $# -gt 0 ]; do
    case "$1" in
        --compare) COMPARE=1 ;;
        -j) shift; MAX_JOBS="${1:-}" ;;
        -h|--help) sed -n '4,7p' "${BASH_SOURCE[0]}" | cut -c3-; exit 0 ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
    shift
done
if ! [[ "$MAX_JOBS" =~ ^[1-9][0-9]*$ ]]; then
    echo "-j needs a positive number" >&2
    exit 2
fi

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    RED=$'\e[31m' GREEN=$'\e[32m' YELLOW=$'\e[33m' BLUE=$'\e[34m'
    BOLD=$'\e[1m' DIM=$'\e[2m' RESET=$'\e[0m'
else
    RED='' GREEN='' YELLOW='' BLUE='' BOLD='' DIM='' RESET=''
fi
[ -t 1 ] && CLEAR_LINE=$'\r\e[K' || CLEAR_LINE=''

WORK="$(mktemp -d)"
trap 'kill $(jobs -p) 2>/dev/null; rm -rf "$WORK"' EXIT
trap 'exit 130' INT TERM

n_ok=0 n_fail=0 n_info=0
FAILURES=()
START=$SECONDS

section() { printf '\n%s%s▶ %s%s\n' "$BOLD" "$BLUE" "$1" "$RESET"; }

report() {  # status label detail
    case "$1" in
        ok)   n_ok=$((n_ok + 1));     printf '  %s✔ ok  %s  %-36s %s%s%s\n' "$GREEN" "$RESET" "$2" "$DIM" "$3" "$RESET" ;;
        info) n_info=$((n_info + 1)); printf '  %s● info%s %-36s %s\n' "$YELLOW" "$RESET" "$2" "$3" ;;
        *)    n_fail=$((n_fail + 1)); FAILURES+=("$2: $3")
              printf '  %s✘ FAIL%s %-36s %s%s%s\n' "$RED" "$RESET" "$2" "$RED" "$3" "$RESET" ;;
    esac
}

# Prints "<facets> <lowest z> <area of the facets at z = 0> <edges not shared by exactly two facets>"
stl_stats() {
    LC_ALL=C awk '
        $1 == "vertex" {
            n++; x[n] = $2; y[n] = $3; z[n] = $4
            if (!seen || $4 < low) { low = $4; seen = 1 }
            if (n == 3) {
                n = 0; facets++
                for (i = 1; i <= 3; i++) {
                    p = x[i] " " y[i] " " z[i]; j = i % 3 + 1; q = x[j] " " y[j] " " z[j]
                    edges[p < q ? p "|" q : q "|" p]++
                }
                if (z[1]^2 < 1e-6 && z[2]^2 < 1e-6 && z[3]^2 < 1e-6) {
                    a = (x[2]-x[1])*(y[3]-y[1]) - (x[3]-x[1])*(y[2]-y[1])
                    bed += (a < 0 ? -a : a) / 2
                }
            }
        }
        END { for (e in edges) if (edges[e] != 2) open++; printf "%d %.3f %.0f %d\n", facets, low, bed, open }' "$1"
}

first_problem() {
    grep -m1 -E 'ERROR|WARNING' "$1" | cut -c1-110
}

# Renders one part with the given backend (empty: OpenSCAD without backend selection), prints "status<TAB>detail"
try_part() {  # backend stl log part defines...
    local backend="$1" stl="$2" log="$3" part="$4"; shift 4
    local facets low bed open
    if ! openscad ${backend:+--backend="$backend"} -o "$stl" --export-format asciistl -D "build_mode=\"$part\"" "$@" build.scad > "$log" 2>&1; then
        printf 'fail\tOpenSCAD failed: %s\n' "$(first_problem "$log")"
    elif grep -qE 'ERROR|WARNING' "$log"; then
        printf 'fail\t%s\n' "$(first_problem "$log")"
    elif [ ! -s "$stl" ]; then
        printf 'fail\tempty STL\n'
    else
        read -r facets low bed open < <(stl_stats "$stl")
        # Manifold reports NoError even for solids that only touch at an edge, so the edges are checked too
        if [ "$backend" = Manifold ] && { ! grep -qE 'Status: *NoError' "$log" || [ "$open" -ne 0 ]; } \
            || [ "$backend" != Manifold ] && ! grep -qE 'Simple: *yes' "$log"; then
            printf 'fail\tmesh is not a valid 2-manifold\n'
        elif ! LC_ALL=C awk -v z="$low" 'BEGIN { exit !(z^2 < 1e-6) }'; then
            printf 'fail\tdoes not sit on z = 0 (lowest z = %s)\n' "$low"
        elif [ "$bed" -le 0 ]; then
            printf 'fail\tno flat underside at z = 0\n'
        else
            printf 'ok\t%s facets, %s mm² on the bed\n' "$facets" "$bed"
        fi
    fi
}

# Each job writes "status<TAB>detail" to its result file
# Parts that fail with Manifold are tried again with CGAL, which is slower but more robust
job_part() {  # result part defines...
    local result="$1" stl="${1%.result}.stl" log="${1%.result}.log" out retry; shift
    out=$(try_part "$BACKEND" "$stl" "$log" "$@")
    if [ "$BACKEND" = Manifold ] && [[ "$out" == fail* ]]; then
        rm -f "$stl"
        retry=$(try_part CGAL "$stl" "$log" "$@")
        if [[ "$retry" == ok* ]]; then
            out=$(printf 'info\tonly valid with --backend=CGAL, Manifold: %s' "${out#*$'\t'}")
        else
            out=$(printf 'fail\tManifold: %s; CGAL: %s' "${out#*$'\t'}" "${retry#*$'\t'}")
        fi
    fi
    printf '%s\n' "$out" > "$result"
    rm -f "$log" "$stl"
}

job_view() {  # result view defines...
    local result="$1" view="$2" stl="${1%.result}.stl" log="${1%.result}.log"; shift 2
    if ! openscad -o "$stl" --export-format asciistl -D "build_mode=\"$view\"" "$@" build.scad > "$log" 2>&1; then
        printf 'fail\tOpenSCAD failed: %s\n' "$(first_problem "$log")" > "$result"
    elif grep -qE 'ERROR|WARNING' "$log"; then
        printf 'fail\t%s\n' "$(first_problem "$log")" > "$result"
    elif [ ! -s "$stl" ]; then
        printf 'fail\tempty STL\n' > "$result"
    else
        printf 'ok\trenders without errors\n' > "$result"
    fi
    rm -f "$stl" "$log"
}

job_reject() {  # result defines...
    local result="$1" log="${1%.result}.log" stl="${1%.result}.stl"; shift
    openscad -o "$stl" --export-format asciistl "$@" build.scad > "$log" 2>&1
    if grep -q 'Assertion' "$log"; then
        printf 'ok\trejected by assert\n' > "$result"
    else
        printf 'fail\tinvalid value was accepted\n' > "$result"
    fi
    rm -f "$stl" "$log"
}

job_compare() {  # result part
    local result="$1" part="$2" old="${1%.result}.old.stl" new="${1%.result}.new.stl"
    openscad -o "$new" --export-format asciistl -D "build_mode=\"$part\"" build.scad > /dev/null 2>&1
    (cd "$WORK/head" && openscad -o "$old" --export-format asciistl -D "build_mode=\"$part\"" build.scad > /dev/null 2>&1)
    if [ ! -s "$new" ] || [ ! -s "$old" ]; then
        printf 'info\tnot comparable, one version did not render\n' > "$result"
    elif cmp -s <(grep vertex "$old" | LC_ALL=C sort) <(grep vertex "$new" | LC_ALL=C sort); then
        printf 'ok\tidentical to HEAD\n' > "$result"
    else
        printf 'info\tgeometry differs from HEAD\n' > "$result"
    fi
    rm -f "$old" "$new"
}

# Runs the queued jobs in parallel and reports them in queue order
QUEUE_LABELS=()
QUEUE_CMDS=()
queue() {  # label command...
    QUEUE_LABELS+=("$1"); shift
    local quoted
    printf -v quoted '%q ' "$@"
    QUEUE_CMDS+=("$quoted")
}

run_queue() {
    local total=${#QUEUE_CMDS[@]} next=0 shown=0 running=0 id status detail
    local dir="$WORK/batch_$RANDOM$RANDOM"
    mkdir -p "$dir"
    while [ "$shown" -lt "$total" ]; do
        while [ "$next" -lt "$total" ] && [ "$running" -lt "$MAX_JOBS" ]; do
            eval "${QUEUE_CMDS[$next]}" "$dir/$next.result" '&'
            next=$((next + 1)) running=$((running + 1))
        done
        [ -t 1 ] && printf '%s  %s%d/%d done, running: %s ...%s' "$CLEAR_LINE" "$DIM" "$shown" "$total" "${QUEUE_LABELS[$shown]}" "$RESET"
        wait -n 2>/dev/null
        running=$((running - 1))
        while [ "$shown" -lt "$total" ] && [ -s "$dir/$shown.result" ]; do
            IFS=$'\t' read -r status detail < "$dir/$shown.result"
            printf '%s' "$CLEAR_LINE"
            report "$status" "${QUEUE_LABELS[$shown]}" "$detail"
            shown=$((shown + 1))
        done
        if [ "$running" -eq 0 ] && [ "$next" -ge "$total" ] && [ "$shown" -lt "$total" ]; then
            printf '%s' "$CLEAR_LINE"
            report fail "${QUEUE_LABELS[$shown]}" "job ended without a result"
            shown=$((shown + 1))
        fi
    done
    # A job still cleans up after writing its result, the next queue must not count it as its own
    wait
    printf '%s' "$CLEAR_LINE"
    QUEUE_LABELS=()
    QUEUE_CMDS=()
}

# Wrappers with the result file as first argument, as appended by run_queue
wrap_part() { local part="$1" result="${*: -1}"; local defs=("${@:2:$#-2}"); job_part "$result" "$part" "${defs[@]+"${defs[@]}"}"; }
wrap_view() { local result="${*: -1}"; job_view "$result" "${@:1:$#-1}"; }
wrap_reject() { local result="${*: -1}"; job_reject "$result" "${@:1:$#-1}"; }
wrap_compare() { job_compare "$2" "$1"; }

same_list() {  # label expected actual
    if [ "$2" = "$3" ]; then
        report ok "$1" "$(wc -w <<< "$2") entries"
    else
        report fail "$1" "expected [$2], found [$3]"
    fi
}

sorted() { tr ' ' '\n' <<< "$*" | grep -v '^$' | LC_ALL=C sort | tr '\n' ' ' | sed 's/ $//'; }

printf '%s🎄 LED Xmas Tree validation%s  %s(%d parallel jobs)%s\n' "$BOLD" "$RESET" "$DIM" "$MAX_JOBS" "$RESET"

# ---------------------------------------------------------------------------
section "Tools and files"
if command -v openscad > /dev/null; then
    version=$(openscad --version 2>&1)
    # Newer versions choose between the Manifold and CGAL backends
    BACKEND=""
    if grep -q -- '--backend' < <(openscad --help 2>&1); then BACKEND=Manifold; fi
    if [[ "$version" == *2021.01* || -n "$BACKEND" ]]; then
        report ok "OpenSCAD" "$version"
    else
        report info "OpenSCAD" "$version, project expects 2021.01 or a version with Manifold backend"
    fi
else
    report fail "OpenSCAD" "not found"
    printf '\n%sAborted, OpenSCAD is required.%s\n' "$RED" "$RESET"
    exit 1
fi
for file in build.scad defines.scad pot.scad lid.scad stem.scad tree.scad snowcap.scad star.scad \
            generator.sh release.sh fonts/Space_Mono/SpaceMono-Bold.ttf fonts/Space_Mono/OFL.txt \
            fonts/Pathway_Gothic_One/PathwayGothicOne-Regular.ttf fonts/Pathway_Gothic_One/OFL.txt; do
    if [ -s "$file" ]; then report ok "$file" "present"; else report fail "$file" "missing"; fi
done

# ---------------------------------------------------------------------------
section "Project consistency"
expected=$(sorted "${PARTS[@]}")
same_list "Parts in generator.sh" "$expected" \
    "$(sorted "$(sed -nE 's/^PARTS=\((.*)\)/\1/p' generator.sh)")"
same_list "build_mode branches" "$(sorted "${PARTS[@]}" "${VIEWS[@]}")" \
    "$(sorted "$(grep -oE 'build_mode == "[a-z0-9_]+"' build.scad | cut -d'"' -f2 | tr '\n' ' ')")"
same_list "Parts in assembly()" "$(sorted "${PARTS[@]}" "${NON_PRINTED[@]}")" \
    "$(sorted "$(sed -n '/^assembly_parts = \[/,/^\];/p' build.scad | grep -oE '\["[a-z0-9_]+"' | cut -d'"' -f2 | tr '\n' ' ')")"

version_number=$(sed -nE 's/^txt_version = "([^"]*)";.*/\1/p' defines.scad)
if [[ "$version_number" =~ ^20[0-9]{2}\.[1-9][0-9]*$ ]]; then
    report ok "txt_version" "$version_number"
else
    report fail "txt_version" "expected <year>.<number>, found [$version_number]"
fi

# ---------------------------------------------------------------------------
section "Printed parts (default parameters)"
for part in "${PARTS[@]}"; do
    queue "$part" wrap_part "$part"
done
run_queue

# ---------------------------------------------------------------------------
section "Assembly views"
for view in "${VIEWS[@]}"; do
    queue "$view" wrap_view "$view"
    queue "$view esp_board=s3_mini" wrap_view "$view" -D 'esp_board="s3_mini"'
done
run_queue

# ---------------------------------------------------------------------------
section "Parameter range (N_corners ${CORNERS[0]}-${CORNERS[-1]}, N_tiers ${TIERS[0]}-${TIERS[-1]})"
for part in "${CORNER_PARTS[@]}"; do
    for c in "${CORNERS[@]}"; do
        queue "$part corners=$c" wrap_part "$part" -D "N_corners=$c"
    done
done
for part in "${GRID_PARTS[@]}"; do
    for c in "${CORNERS[@]}"; do
        for t in "${TIERS[@]}"; do
            queue "$part corners=$c tiers=$t" wrap_part "$part" -D "N_corners=$c" -D "N_tiers=$t"
        done
    done
done
run_queue

# ---------------------------------------------------------------------------
section "Invalid values are rejected"
queue "N_corners=2" wrap_reject -D 'build_mode="pot_d1_mini"' -D N_corners=2
queue "N_corners=7" wrap_reject -D 'build_mode="pot_d1_mini"' -D N_corners=7
queue "N_tiers=2" wrap_reject -D 'build_mode="pot_d1_mini"' -D N_tiers=2
queue "N_tiers=6" wrap_reject -D 'build_mode="pot_d1_mini"' -D N_tiers=6
queue "h_pot=33" wrap_reject -D 'build_mode="pot_d1_mini"' -D h_pot=33
queue "d_pot_bottom=56" wrap_reject -D 'build_mode="pot_d1_mini"' -D d_pot_bottom=56
queue "h_trunk=5" wrap_reject -D 'build_mode="pot_d1_mini"' -D h_trunk=5
queue "a_button_usb=10" wrap_reject -D 'build_mode="pot_d1_mini"' -D N_corners=3 -D a_button_usb=10
queue "txt_version too long" wrap_reject -D 'build_mode="pot_d1_mini"' -D 'txt_version="2026.1000"'
queue "esp_board unknown" wrap_reject -D 'build_mode="all"' -D 'esp_board="c3_mini"'
queue "unknown build_mode" wrap_reject -D 'build_mode="does_not_exist"'
run_queue

# ---------------------------------------------------------------------------
if [ "$COMPARE" = 1 ]; then
    section "Geometry compared to git HEAD"
    mkdir -p "$WORK/head"
    if git archive HEAD | tar -x -C "$WORK/head"; then
        for part in "${PARTS[@]}"; do
            queue "$part" wrap_compare "$part"
        done
        run_queue
    else
        report fail "git HEAD" "could not be extracted"
    fi
fi

# ---------------------------------------------------------------------------
elapsed=$((SECONDS - START))
printf '\n%s────────────────────────────────────────────%s\n' "$DIM" "$RESET"
if [ "$n_fail" -eq 0 ]; then
    printf '%s%s✔ All checks passed%s  %d ok, %d info, %dm %02ds\n' \
        "$BOLD" "$GREEN" "$RESET" "$n_ok" "$n_info" $((elapsed / 60)) $((elapsed % 60))
    exit 0
fi
printf '%s%s✘ %d check(s) failed%s  %d ok, %d info, %dm %02ds\n' \
    "$BOLD" "$RED" "$n_fail" "$RESET" "$n_ok" "$n_info" $((elapsed / 60)) $((elapsed % 60))
for failure in "${FAILURES[@]}"; do
    printf '  %s- %s%s\n' "$RED" "$failure" "$RESET"
done
exit 1
