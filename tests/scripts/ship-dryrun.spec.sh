#!/usr/bin/env bash
# Shipping must be checkable without credentials: one command, one slug, and the dry run stops
# before the build and the network while proving both halves would run.
set -uo pipefail
cd "$(dirname "$0")/../.."

fail=0

if ! command -v node >/dev/null 2>&1; then
    echo "skip: node not installed"
    exit 0
fi

# Run against isolated fixtures for the retired sample.
fixture="$(mktemp -d)" || exit 1
trap 'rm -rf -- "$fixture"' EXIT
cp -R scripts "$fixture/" || exit 1
cd "$fixture" || exit 1
mkdir projects
printf '{}\n' > projects/coin-rush.project.json
printf '{"name":"Coin Rush","placeId":1,"universeId":1}\n' > projects/coin-rush.publish.json

OUT="$(env -u ROBLOX_API_KEY -u ROBLOX_UNIVERSE_ID -u ROBLOX_PLACE_ID ./scripts/ship.sh coin-rush --dry-run 2>&1)"
STATUS=$?

if [ "$STATUS" -eq 0 ]; then
    echo "ok   the dry run exits zero without credentials"
else
    echo "FAIL shipping needs no credentials (exit $STATUS)"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "publish: POST https://apis.roblox.com/universes/v1/"; then
    echo "ok   it reaches the place publish half"
else
    echo "FAIL it runs the publish half"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "PATCH https://apis.roblox.com/cloud/v2/universes/"; then
    echo "ok   it reaches the storefront half"
else
    echo "FAIL it runs the storefront half"
    echo "$OUT"
    fail=1
fi

if printf '%s' "$OUT" | grep -q "art: build/storefront/coin-rush/"; then
    echo "ok   it says where the art goes"
else
    echo "FAIL it names the art it would write"
    echo "$OUT"
    fail=1
fi

OUT_MISSING="$(./scripts/ship.sh no-such-game --dry-run 2>&1)"
if [ "$?" -ne 0 ] && printf '%s' "$OUT_MISSING" | grep -q "missing projects/no-such-game"; then
    echo "ok   an unknown slug fails naming the missing file"
else
    echo "FAIL an unknown slug should fail clearly"
    echo "$OUT_MISSING"
    fail=1
fi

if [ "$fail" -ne 0 ]; then
    echo "ship-dryrun tests FAILED"
    exit 1
fi
echo "ship-dryrun tests passed"
