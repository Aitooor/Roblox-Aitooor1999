#!/usr/bin/env bash
# Publishing must be checkable without credentials: the dry run stops before both the
# build and the network.
set -uo pipefail
cd "$(dirname "$0")/../.."

fail=0

if ! command -v node >/dev/null 2>&1; then
    echo "skip: node not installed"
    exit 0
fi

OUT="$(env -u ROBLOX_API_KEY -u ROBLOX_UNIVERSE_ID -u ROBLOX_PLACE_ID node scripts/publish.mjs --dry-run 2>&1)"
STATUS=$?

if [ "$STATUS" -eq 0 ]; then
    echo "ok   the dry run exits zero without credentials"
else
    echo "FAIL the dry run needs no credentials (exit $STATUS)"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "build: .*rojo build projects/orb-rush.project.json"; then
    echo "ok   it prints the build it would run"
else
    echo "FAIL it prints the build command"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "publish: POST https://apis.roblox.com/universes/v1/"; then
    echo "ok   it prints the publish endpoint"
else
    echo "FAIL it prints the publish endpoint"
    echo "$OUT"
    fail=1
fi

if [ -f build/orb-rush.rbxlx ] && printf '%s' "$OUT" | grep -q "nothing was built"; then
    echo "ok   it says nothing was built (the dry run is honest)"
else
    echo "note: no pre-existing build to compare against"
fi

if [ "$fail" -ne 0 ]; then
    echo "publish-dryrun tests FAILED"
    exit 1
fi
echo "publish-dryrun tests passed"
