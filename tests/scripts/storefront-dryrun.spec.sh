#!/usr/bin/env bash
# The storefront must be verifiable on a machine with no Roblox credentials at all.
set -uo pipefail
cd "$(dirname "$0")/../.."

fail=0

if ! command -v node >/dev/null 2>&1; then
    echo "skip: node not installed"
    exit 0
fi

OUT="$(env -u ROBLOX_API_KEY -u ROBLOX_UNIVERSE_ID -u ROBLOX_PLACE_ID node scripts/storefront.mjs --dry-run 2>&1)"
STATUS=$?

if [ "$STATUS" -eq 0 ]; then
    echo "ok   the dry run exits zero without credentials"
else
    echo "FAIL the dry run needs no credentials (exit $STATUS)"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "PATCH https://apis.roblox.com/cloud/v2/universes"; then
    echo "ok   it prints the universe patch it would send"
else
    echo "FAIL it prints the request list"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "game-icon"; then
    echo "FAIL it should not claim to upload an icon: the API has no such endpoint"
    echo "$OUT"
    fail=1
else
    echo "ok   it sends no art request"
fi

if printf '%s' "$OUT" | grep -q "would write build/storefront/"; then
    echo "ok   it says which art files it would write"
else
    echo "FAIL it should list the art files"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "manual drag"; then
    echo "ok   it says the icon is a manual drag"
else
    echo "FAIL it should explain why the art is written instead of uploaded"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "nothing was"; then
    echo "ok   it says nothing was sent"
else
    echo "FAIL it should say nothing was sent"
    echo "$OUT"
    fail=1
fi

if [ "$fail" -ne 0 ]; then
    echo "storefront-dryrun tests FAILED"
    exit 1
fi
echo "storefront-dryrun tests passed"
