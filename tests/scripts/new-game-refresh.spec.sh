#!/usr/bin/env bash
# Adding a capability to a game must be a manifest edit plus a refresh, with the
# project derived from the manifest: nothing hand-written, and nothing forgotten.
set -uo pipefail
cd "$(dirname "$0")/../.."

NAME="ZzRefreshGame"
SLUG="zz-refresh-game"
GAME_DIR="src/games/$SLUG"
PROJECT="projects/$SLUG.project.json"
fail=0

cleanup() {
    rm -rf "$GAME_DIR"
    rmdir "src/games" 2>/dev/null || true
    rm -f "$PROJECT"
}
trap cleanup EXIT
cleanup

scripts/new-game.sh "$NAME" Feedback >/dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "ok   the game is created"
else
    echo "FAIL the game is created"
    fail=1
fi

# A refresh regenerates the same file: the manifest is the only source.
cp "$PROJECT" "$PROJECT.before"
scripts/new-game.sh --refresh "$NAME" >/dev/null 2>&1
if [ $? -eq 0 ] && cmp -s "$PROJECT" "$PROJECT.before"; then
    echo "ok   a refresh is idempotent"
else
    echo "FAIL a refresh changed the project with no manifest change"
    fail=1
fi
rm -f "$PROJECT.before"

# A new capability in the manifest reaches the project on the next refresh.
node -e 'const fs=require("fs"); const p=process.argv[1]; fs.writeFileSync(p, fs.readFileSync(p,"utf8").replace("        \"Feedback\",", "        \"Feedback\",\n        \"Hud\","));' "$GAME_DIR/shared/Game.lua"
scripts/new-game.sh --refresh "$NAME" >/dev/null 2>&1
if grep -q 'capabilities/Hud/' "$PROJECT"; then
    echo "ok   a capability added to the manifest is mapped after a refresh"
else
    echo "FAIL the refreshed project did not gain the new capability"
    fail=1
fi

if [ "$fail" -ne 0 ]; then
    echo "new-game-refresh tests FAILED"
    exit 1
fi
echo "new-game-refresh tests passed"
