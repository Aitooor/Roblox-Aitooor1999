#!/usr/bin/env bash
# End-to-end test of scripts/new-game.sh. It generates throwaway games named
# ZzTestGame (plus a fixture capability named ZzTestCap) and removes every
# artefact afterwards, so a green run leaves no trace in the repo.
set -uo pipefail
cd "$(dirname "$0")/../.."

NAME="ZzTestGame"
CAPABILITY="ZzTestCap"
GAME_DIR="src/games/$NAME"
CAPABILITY_DIR="src/framework/capabilities/$CAPABILITY"
PROJECT="projects/zz-test-game.project.json"
fail=0

cleanup() {
    rm -rf "$GAME_DIR" "$CAPABILITY_DIR"
    rm -f "$PROJECT" "build/$NAME.rbxlx"
}
trap cleanup EXIT
cleanup

expect_ok() { # $1 = label, $2 = exit code
    if [ "$2" -eq 0 ]; then
        echo "ok   $1"
    else
        echo "FAIL $1 (exit $2)"
        fail=1
    fi
}

expect_fail() { # $1 = label, $2 = exit code
    if [ "$2" -ne 0 ]; then
        echo "ok   $1"
    else
        echo "FAIL $1 (expected a non-zero exit)"
        fail=1
    fi
}

expect_file() { # $1 = label, $2 = path
    if [ -f "$2" ]; then
        echo "ok   $1"
    else
        echo "FAIL $1 ($2 missing)"
        fail=1
    fi
}

# A capability-free game must still generate a valid, buildable project.
scripts/new-game.sh "$NAME" >/dev/null
expect_ok "generator exits 0" $?
expect_file "manifest written" "$GAME_DIR/shared/Game.lua"
expect_file "server host written" "$GAME_DIR/server/Bootstrap.server.lua"
expect_file "client host written" "$GAME_DIR/client/Bootstrap.client.lua"
expect_file "project written" "$PROJECT"

ROJO="${ROJO:-}"
if [ -z "$ROJO" ] && [ -x "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo" ]; then
    ROJO="$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo"
fi
if [ -n "$ROJO" ]; then
    mkdir -p build
    "$ROJO" build "$PROJECT" -o "build/$NAME.rbxlx" >/dev/null 2>&1
    expect_ok "generated project builds with rojo" $?
else
    echo "skip: rojo not found"
fi

# Running twice must refuse and change nothing.
scripts/new-game.sh "$NAME" >/dev/null 2>&1
expect_fail "refuses to overwrite an existing game" $?

# An unknown capability must be rejected and write nothing.
rm -rf "$GAME_DIR" "$PROJECT"
scripts/new-game.sh "$NAME" NoSuchCapability >/dev/null 2>&1
expect_fail "rejects an unknown capability" $?
if [ ! -e "$GAME_DIR" ] && [ ! -e "$PROJECT" ]; then
    echo "ok   wrote nothing on rejection"
else
    echo "FAIL wrote nothing on rejection"
    fail=1
fi

# A malformed name must be rejected before writing anything.
scripts/new-game.sh "orb rush" >/dev/null 2>&1
expect_fail "rejects a malformed name" $?
scripts/new-game.sh "123" >/dev/null 2>&1
expect_fail "rejects a name starting with a digit" $?

# A capability that exists is accepted and is mapped in all three realms.
mkdir -p "$CAPABILITY_DIR"
scripts/new-game.sh "$NAME" "$CAPABILITY" >/dev/null 2>&1
expect_ok "accepts a real capability" $?
if [ -f "$PROJECT" ] && [ "$(grep -c "capabilities/$CAPABILITY/" "$PROJECT")" -eq 3 ]; then
    echo "ok   capability mapped in all three realms"
else
    echo "FAIL capability mapped in all three realms"
    fail=1
fi

if [ "$fail" -ne 0 ]; then
    echo "new-game tests FAILED"
    exit 1
fi
echo "new-game tests passed"
