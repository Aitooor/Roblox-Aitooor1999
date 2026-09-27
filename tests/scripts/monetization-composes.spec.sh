#!/usr/bin/env bash
# Generates a throwaway game that composes the shop, monetization and analytics
# capabilities and builds it.
set -uo pipefail
cd "$(dirname "$0")/../.."

NAME="ZzMonetizationGame"
SLUG="zz-monetization-game"
GAME_DIR="src/games/$SLUG"
PROJECT="projects/$SLUG.project.json"
CAPABILITIES="Shop Monetization Analytics"
fail=0

cleanup() {
    rm -rf "$GAME_DIR"
    rmdir "src/games" 2>/dev/null || true
    rm -f "$PROJECT" "build/$NAME.rbxlx"
}
trap cleanup EXIT
cleanup

ROJO="${ROJO:-}"
if [ -z "$ROJO" ] && [ -x "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo" ]; then
    ROJO="$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo"
fi
if [ -z "$ROJO" ]; then
    ROJO="$(command -v rojo || true)"
fi

# shellcheck disable=SC2086
scripts/new-game.sh "$NAME" $CAPABILITIES >/dev/null
if [ $? -eq 0 ]; then
    echo "ok   a game composes the monetization layer"
else
    echo "FAIL a game composes the monetization layer"
    fail=1
fi

for capability in $CAPABILITIES; do
    for realm in shared server; do
        if grep -q "capabilities/$capability/$realm" "$PROJECT"; then
            echo "ok   $capability/$realm is mapped"
        else
            echo "FAIL $capability/$realm is mapped"
            fail=1
        fi
    done
done

if [ -n "$ROJO" ]; then
    mkdir -p build
    "$ROJO" build "$PROJECT" -o "build/$NAME.rbxlx" >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "ok   the composed project builds"
    else
        echo "FAIL the composed project builds"
        fail=1
    fi
else
    echo "skip: rojo not found"
fi

if [ "$fail" -ne 0 ]; then
    echo "monetization-composes tests FAILED"
    exit 1
fi
echo "monetization-composes tests passed"
