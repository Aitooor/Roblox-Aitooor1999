#!/usr/bin/env bash
# Ship a game in one step: build the place, publish the version, push the name and description,
# and write the art for the one manual drag. The only argument is the game's slug, and every path
# follows from it — there is nothing else to remember.
#
#   scripts/ship.sh <slug> [--dry-run]
#
# With --dry-run it prints exactly what it would do and touches nothing.
set -eu

if [ "$#" -lt 1 ]; then
    echo "usage: scripts/ship.sh <slug> [--dry-run]" >&2
    exit 2
fi

SLUG="$1"
DRY_RUN=""
if [ "${2:-}" = "--dry-run" ]; then
    DRY_RUN="--dry-run"
fi

PROJECT="projects/$SLUG.project.json"
PUBLISH="projects/$SLUG.publish.json"
RBXLX="build/$SLUG.rbxlx"

for file in "$PROJECT" "$PUBLISH"; do
    if [ ! -f "$file" ]; then
        echo "missing $file: a game needs its Rojo project and its publish config" >&2
        exit 1
    fi
done

node scripts/publish.mjs --project "$PROJECT" --publish "$PUBLISH" --rbxlx "$RBXLX" $DRY_RUN
node scripts/storefront.mjs --project "$PUBLISH" $DRY_RUN

echo "art: build/storefront/$SLUG/icon-512.png + thumbnail-1920x1080.png — drag them in; the API cannot upload them"
