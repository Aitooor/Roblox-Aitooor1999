#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: docker is not installed or not in PATH." >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "Error: 'docker compose' plugin is not available." >&2
  exit 1
fi

if [[ ! -f .env ]]; then
  echo "Error: $SCRIPT_DIR/.env not found." >&2
  echo "Create it first:" >&2
  echo "  cp \"$SCRIPT_DIR/.env.example\" \"$SCRIPT_DIR/.env\"" >&2
  echo "  nano \"$SCRIPT_DIR/.env\"" >&2
  exit 1
fi

echo "Building and starting AldoAitor Swarm Hub..."
docker compose up -d --build

echo "Waiting up to 60s for swarm-hub healthcheck..."
deadline=$((SECONDS + 60))
while (( SECONDS < deadline )); do
  status="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}starting{{end}}' "$(docker compose ps -q swarm-hub)" 2>/dev/null || echo "starting")"
  if [[ "$status" == "healthy" ]]; then
    echo "swarm-hub is healthy!"
    echo ""
    echo "First installation only: create personal access tokens if needed."
    echo "  docker compose exec swarm-hub /app/swarm-hub token create --actor aitor --role admin --label primary"
    echo "  docker compose exec swarm-hub /app/swarm-hub token create --actor aldo --role admin --label chatgpt"
    exit 0
  fi
  if [[ "$status" == "unhealthy" ]]; then
    echo "Error: swarm-hub reported unhealthy. Check logs with: docker compose logs swarm-hub" >&2
    exit 1
  fi
  sleep 2
done

echo "Error: timed out waiting for swarm-hub healthcheck after 60s." >&2
docker compose ps
exit 1
