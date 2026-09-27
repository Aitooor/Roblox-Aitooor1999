#!/usr/bin/env bash
# Every game's committed Rojo project must map every capability its manifest declares.
# This is the cheap half of tests/scripts/place-structure.spec.mjs (which builds): it needs
# no Rojo, so it runs anywhere and fails the moment a game adds a capability and forgets
# the refresh — the exact gap that shipped an un-bootable project once.
set -uo pipefail
cd "$(dirname "$0")/../.."

fail=0
checked=0

for manifest in src/games/*/shared/Game.lua; do
    [ -e "$manifest" ] || continue
    slug="$(basename "$(dirname "$(dirname "$manifest")")")"
    project="projects/$slug.project.json"

    if [ ! -f "$project" ]; then
        echo "FAIL $slug has a manifest but no $project"
        fail=1
        continue
    fi

    missing=""
    while IFS= read -r capability; do
        [ -n "$capability" ] || continue
        # Every realm the capability is written for must be mapped: losing only the server
        # part leaves a capability that boots and does nothing.
        for realm in shared server client; do
            if [ -d "src/framework/capabilities/$capability/$realm" ] && ! grep -q "capabilities/$capability/$realm" "$project"; then
                missing="$missing $capability/$realm"
            fi
        done
    done < <(sed -n '/Capabilities = {/,/}/p' "$manifest" | grep -oE '"[A-Za-z0-9_]+"' | tr -d '"')

    checked=$((checked + 1))
    if [ -z "$missing" ]; then
        echo "ok   $slug maps every capability it declares"
    else
        echo "FAIL $slug is missing:$missing"
        echo "     hint: scripts/new-game.sh --refresh $slug"
        fail=1
    fi
done

if [ "$checked" -eq 0 ]; then
    echo "FAIL no game was found under src/games"
    fail=1
fi

if [ "$fail" -ne 0 ]; then
    echo "games-projects tests FAILED"
    exit 1
fi
echo "games-projects tests passed ($checked game(s))"
