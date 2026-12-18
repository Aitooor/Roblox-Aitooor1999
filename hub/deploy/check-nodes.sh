#!/usr/bin/env bash
set -euo pipefail

# Compare Ubuntu Server mini PC nodes over SSH to pick the least-loaded host.
# Usage:
#   bash check-nodes.sh user@node1 user@node2 ...
#   MINI_PC_HOSTS="user@node1 user@node2" bash check-nodes.sh

hosts=()
if [[ $# -gt 0 ]]; then
  hosts=("$@")
elif [[ -n "${MINI_PC_HOSTS:-}" ]]; then
  # Support space- or comma-separated host list
  IFS=', ' read -r -a hosts <<< "${MINI_PC_HOSTS}"
else
  echo "Usage: $0 <ssh-host> [<ssh-host> ...]" >&2
  echo "   or: MINI_PC_HOSTS='aitor@n100-1 aitor@n100-2' $0" >&2
  exit 1
fi

remote_probe='
  read -r l1 l5 l15 _ < /proc/loadavg
  cores=$(nproc 2>/dev/null || echo 1)
  mem_avail_mb=$(awk "/MemAvailable:/ {printf \"%d\", \$2/1024}" /proc/meminfo)
  disk_free=$(df -BG --output=avail / | tail -n1 | tr -dc "0-9")
  if command -v docker >/dev/null 2>&1; then
    containers=$(docker ps -q 2>/dev/null | wc -l | tr -d " ")
  else
    containers="n/a"
  fi
  printf "%s|%s|%s|%s|%s|%s|%s\n" "$l1" "$l5" "$l15" "$mem_avail_mb" "$cores" "$disk_free" "$containers"
'

printf "%-24s %-18s %-10s %-6s %-10s %-10s\n" \
  "HOST" "LOAD(1m/5m/15m)" "FREE_RAM" "CORES" "DISK_FREE" "DOCKER_UP"
printf "%-24s %-18s %-10s %-6s %-10s %-10s\n" \
  "------------------------" "------------------" "----------" "------" "----------" "----------"

best_host=""
best_load=""

for host in "${hosts[@]}"; do
  [[ -z "$host" ]] && continue
  if output=$(ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new "$host" "$remote_probe" 2>/dev/null); then
    IFS='|' read -r l1 l5 l15 mem_mb cores disk_gb containers <<< "$output"
    printf "%-24s %-18s %-10s %-6s %-10s %-10s\n" \
      "$host" "${l1}/${l5}/${l15}" "${mem_mb}MB" "$cores" "${disk_gb}GB" "$containers"
    if [[ -z "$best_load" ]] || awk -v a="$l1" -v b="$best_load" 'BEGIN { exit !(a < b) }'; then
      best_load="$l1"
      best_host="$host"
    fi
  else
    printf "%-24s %-18s %-10s %-6s %-10s %-10s\n" \
      "$host" "UNREACHABLE" "-" "-" "-" "-"
  fi
done

echo ""
if [[ -n "$best_host" ]]; then
  echo "Lowest-load node: $best_host (1m load = $best_load)"
else
  echo "No reachable nodes found." >&2
  exit 1
fi
