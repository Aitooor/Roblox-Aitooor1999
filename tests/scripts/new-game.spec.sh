#!/usr/bin/env bash
# End-to-end test of scripts/new-game.sh. It generates throwaway games named
# ZzTestGame (plus a fixture capability named ZzTestCap) and removes every
# artefact afterwards, so a green run leaves no trace in the repo.
set -uo pipefail
cd "$(dirname "$0")/../.."

NAME="ZzTestGame"
SLUG="zz-test-game"
CAPABILITY="ZzTestCap"
GAME_DIR="src/games/$SLUG"
CAPABILITY_DIR="src/framework/capabilities/$CAPABILITY"
PROJECT="projects/$SLUG.project.json"
fail=0

cleanup() {
    rm -rf "$GAME_DIR" "$CAPABILITY_DIR"
    rmdir "src/games" "src/framework/capabilities" 2>/dev/null || true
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

# Same resolution order as scripts/verify.sh, so the build checks actually run.
rojo_bin() {
    if [ -n "${ROJO:-}" ] && [ -x "${ROJO:-}" ]; then
        echo "$ROJO"
        return
    fi
    if [ -x "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo" ]; then
        echo "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo"
        return
    fi
    command -v rojo || true
}

# --- a capability-free game ---------------------------------------------------
scripts/new-game.sh "$NAME" >/dev/null
expect_ok "generator exits 0" $?
expect_file "manifest written" "$GAME_DIR/shared/Game.lua"
expect_file "server host written" "$GAME_DIR/server/Bootstrap.server.lua"
expect_file "client host written" "$GAME_DIR/client/Bootstrap.client.lua"
expect_file "project written" "$PROJECT"

if command -v stylua >/dev/null 2>&1; then
    stylua --check "$GAME_DIR" >/dev/null 2>&1
    expect_ok "generated game passes stylua --check" $?
else
    echo "skip: stylua not found"
fi

ROJO="$(rojo_bin)"
if [ -n "$ROJO" ]; then
    mkdir -p build
    "$ROJO" build "$PROJECT" -o "build/$NAME.rbxlx" >/dev/null 2>&1
    expect_ok "capability-free project builds with rojo" $?
else
    echo "skip: rojo not found"
fi

# --- fails closed -------------------------------------------------------------
scripts/new-game.sh "$NAME" >/dev/null 2>&1
expect_fail "refuses to overwrite an existing game" $?

rm -rf "$GAME_DIR" "$PROJECT"
scripts/new-game.sh "$NAME" NoSuchCapability >/dev/null 2>&1
expect_fail "rejects an unknown capability" $?
if [ ! -e "$GAME_DIR" ] && [ ! -e "$PROJECT" ]; then
    echo "ok   wrote nothing on rejection"
else
    echo "FAIL wrote nothing on rejection"
    fail=1
fi

scripts/new-game.sh "orb rush" >/dev/null 2>&1
expect_fail "rejects a malformed name" $?
scripts/new-game.sh "123" >/dev/null 2>&1
expect_fail "rejects a name starting with a digit" $?

# A capability without the shared descriptor cannot be resolved in a realm where it
# has no part, so the generator refuses it.
mkdir -p "$CAPABILITY_DIR/shared"
scripts/new-game.sh "$NAME" "$CAPABILITY" >/dev/null 2>&1
expect_fail "rejects a capability without a shared descriptor" $?
rm -rf "$GAME_DIR" "$PROJECT"

# --- a game with a real capability --------------------------------------------
mkdir -p "$CAPABILITY_DIR/shared" "$CAPABILITY_DIR/server" "$CAPABILITY_DIR/client"
printf 'return {\n    Id = "%s",\n}\n' "$CAPABILITY" > "$CAPABILITY_DIR/shared/init.lua"
scripts/new-game.sh "$NAME" "$CAPABILITY" >/dev/null 2>&1
expect_ok "accepts a real capability" $?
for realm in shared server client; do
    if grep -q "capabilities/$CAPABILITY/$realm" "$PROJECT"; then
        echo "ok   capability mapped for $realm"
    else
        echo "FAIL capability mapped for $realm"
        fail=1
    fi
done
if [ -n "$ROJO" ]; then
    "$ROJO" build "$PROJECT" -o "build/$NAME.rbxlx" >/dev/null 2>&1
    expect_ok "project with a capability builds with rojo" $?
fi

if [ "$fail" -ne 0 ]; then
    echo "new-game tests FAILED"
    exit 1
fi
echo "new-game tests passed"
