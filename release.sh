#!/bin/bash
# SPDX-FileCopyrightText: 2026 Karl Schulze
# SPDX-License-Identifier: CERN-OHL-S-2.0
# Packs the test-printed STLs as a release and creates the git tag, pushes nothing
# Usage: ./release.sh [--dry-run]
#   --dry-run   run all checks and build the package, but create no tag
# The version comes from txt_version in defines.scad, the printed STLs from stl/<version>/

set -euo pipefail
export LC_ALL=C.UTF-8

cd "$(dirname "${BASH_SOURCE[0]}")"

NAME=led_signal_xmas_tree
REPO_URL=https://github.com/Theannor/led_signal_xmas_tree

DRY_RUN=0
case "${1:-}" in
    "") ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) sed -n '4,7p' "${BASH_SOURCE[0]}" | cut -c3-; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
esac

# Colors only in a terminal
if [ -t 1 ]; then
    BOLD=$'\e[1m'; RED=$'\e[31m'; GREEN=$'\e[32m'; RESET=$'\e[0m'
else
    BOLD=""; RED=""; GREEN=""; RESET=""
fi

fail() { printf '%s✗ %s%s\n' "$RED" "$1" "$RESET" >&2; exit 1; }
ok() { printf '%s✓%s %s\n' "$GREEN" "$RESET" "$1"; }

for tool in git zip sha256sum openscad; do
    command -v "$tool" > /dev/null || fail "$tool not found"
done

VERSION=$(sed -nE 's/^txt_version = "([^"]*)";.*/\1/p' defines.scad)
[[ "$VERSION" =~ ^20[0-9]{2}\.[1-9][0-9]*$ ]] || fail "txt_version must be <year>.<number>, is '$VERSION'"
PRINTED="stl/$VERSION"
PACKAGE="$NAME-$VERSION"

# Checked again before the tag is created, the checks take a while
check_clean() {
    [ -z "$(git status --porcelain)" ] || fail "Working tree is not clean, commit first"
}

check_clean
[ "$(git branch --show-current)" = main ] || fail "Not on branch main"
! git rev-parse -q --verify "refs/tags/$VERSION" > /dev/null || fail "Tag $VERSION already exists, increase txt_version"
remote_tag=$(git ls-remote --tags origin "refs/tags/$VERSION") || fail "origin is not reachable"
[ -z "$remote_tag" ] || fail "Tag $VERSION already exists on origin, increase txt_version"
[ -d "$PRINTED" ] || fail "$PRINTED is missing, export and print with: ./generator.sh $PRINTED"
COMMIT=$(git rev-parse HEAD)
ok "Version $VERSION, commit ${COMMIT:0:7}"

./check.sh || fail "check.sh failed"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# What is released has to be exactly what was printed
./generator.sh "$WORK/stl"
vertices() { grep vertex "$1" | LC_ALL=C sort; }
mkdir -p "$WORK/$PACKAGE/stl"
for new in "$WORK"/stl/*.stl; do
    part=$(basename "$new")
    [ -s "$PRINTED/$part" ] || fail "$PRINTED/$part is missing"
    cmp -s <(vertices "$new") <(vertices "$PRINTED/$part") \
        || fail "$PRINTED/$part differs from the current model, export and print it again"
    cp "$PRINTED/$part" "$WORK/$PACKAGE/stl/"
done
ok "Printed STLs match the model"

# The package holds the sources as well, CERN-OHL-S requires them and a notice of their location
git archive --prefix="$PACKAGE/source/" "$COMMIT" | tar -x -C "$WORK"
cp "$WORK/$PACKAGE/source/LICENSE" "$WORK/$PACKAGE/source/README.md" "$WORK/$PACKAGE/"
# README.md refers to the images
cp -r "$WORK/$PACKAGE/source/images" "$WORK/$PACKAGE/"
cat > "$WORK/$PACKAGE/SOURCE.txt" <<EOT
LED Signal Xmas Tree $VERSION
License:  CERN-OHL-S-2.0, see LICENSE
Source:   $REPO_URL
Tag:      $VERSION
Commit:   $COMMIT
Built by: $(openscad --version 2>&1)
EOT

OUT=stl/release
mkdir -p "$OUT"
rm -f "$OUT/$PACKAGE.zip" "$OUT/$PACKAGE.zip.sha256"
(cd "$WORK" && zip -qr "$PACKAGE.zip" "$PACKAGE")
(cd "$WORK" && sha256sum "$PACKAGE.zip" > "$PACKAGE.zip.sha256")
cp "$WORK/$PACKAGE.zip" "$WORK/$PACKAGE.zip.sha256" "$OUT/"
ok "$OUT/$PACKAGE.zip"

check_clean
[ "$(git rev-parse HEAD)" = "$COMMIT" ] || fail "HEAD has changed during the release"
if [ "$DRY_RUN" = 1 ]; then
    ok "Dry run, no tag created"
    exit 0
fi
git tag -a "$VERSION" -m "Release $VERSION" "$COMMIT"
ok "Tag $VERSION created locally"

echo
echo "${BOLD}Nothing has been pushed. To publish:${RESET}"
echo "  git push origin main $VERSION"
echo "  gh release create $VERSION $OUT/$PACKAGE.zip $OUT/$PACKAGE.zip.sha256 --title $VERSION --verify-tag --generate-notes"
