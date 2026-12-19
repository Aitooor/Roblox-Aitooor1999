#!/usr/bin/env bash
set -euo pipefail
if [[ ${1:-} == hub_* ]]; then
    export SWARM_HUB_TOKEN="$1"
    shift
fi
if command -v python3 >/dev/null 2>&1 && python3 -V >/dev/null 2>&1; then
    exec python3 -I "$(dirname "$0")/setup-hub.py" "$@"
fi
exec python -I "$(dirname "$0")/setup-hub.py" "$@"
