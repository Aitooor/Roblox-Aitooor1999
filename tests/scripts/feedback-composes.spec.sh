#!/usr/bin/env bash
# Generates a throwaway game that composes Feedback (a client-only capability) and
# builds it, then removes every artefact.
set -uo pipefail
cd "$(dirname "$0")/../.."

NAME="ZzFeedbackGame"
SLUG="zz-feedback-game"
GAME_DIR="src/games/$SLUG"
PROJECT="projects/$SLUG.project.json"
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

scripts/new-game.sh "$NAME" Feedback >/dev/null
if [ $? -eq 0 ]; then
    echo "ok   a game composes Feedback"
else
    echo "FAIL a game composes Feedback"
    fail=1
fi

if grep -q "capabilities/Feedback/client" "$PROJECT"; then
    echo "ok   Feedback's client part is mapped"
else
    echo "FAIL Feedback's client part is mapped"
    fail=1
fi
if grep -q "capabilities/Feedback/server" "$PROJECT"; then
    echo "FAIL Feedback has no server part but one was mapped"
    fail=1
else
    echo "ok   no server part is mapped (Feedback is client-only)"
fi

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
    echo "feedback-composes tests FAILED"
    exit 1
fi
echo "feedback-composes tests passed"
