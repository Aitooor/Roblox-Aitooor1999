#!/usr/bin/env bash
set -euo pipefail

URL="${SWARM_HUB_URL:-https://aldoaitor.casaarias.eu/mcp}"
TOKEN="${1:-${SWARM_HUB_TOKEN:-}}"

if [[ -z "$TOKEN" && -f ".local/hub-tokens/aitor.token" ]]; then
  TOKEN="$(tr -d '\r\n' < .local/hub-tokens/aitor.token)"
fi
if [[ -z "$TOKEN" ]]; then
  read -r -s -p "Pega tu token del Swarm Hub (hub_...): " TOKEN
  echo
fi
if [[ ! "$TOKEN" =~ ^hub_[0-9a-f]{64}$ ]]; then
  echo "Error: token invalido (debe empezar por hub_ + 64 hex)." >&2
  exit 1
fi

STAMP="$(date +%Y%m%d%H%M%S)"
export HUB_SETUP_URL="$URL" HUB_SETUP_TOKEN="$TOKEN" HUB_SETUP_STAMP="$STAMP"

python3 - <<'PY'
import json, os, pathlib, re, shutil

home = pathlib.Path.home()
url = os.environ["HUB_SETUP_URL"]
tok = os.environ["HUB_SETUP_TOKEN"]
stamp = os.environ["HUB_SETUP_STAMP"]
configured = []

def backup(p: pathlib.Path):
    if p.exists():
        shutil.copy2(p, f"{p}.bak-{stamp}")

def patch_json(path: pathlib.Path, root_key: str, server_def: dict, label: str):
    if not path.parent.exists():
        return
    backup(path)
    data = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
    data.setdefault(root_key, {})["swarm-hub"] = server_def
    path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    configured.append(f"{label} ({path})")

patch_json(
    home / ".gemini/config/mcp_config.json",
    "mcpServers",
    {"serverUrl": url, "headers": {"Authorization": f"Bearer {tok}", "X-Hub-Client": "antigravity"}},
    "Antigravity",
)
patch_json(
    home / ".cursor/mcp.json",
    "mcpServers",
    {"url": url, "headers": {"Authorization": f"Bearer {tok}", "X-Hub-Client": "cursor"}},
    "Cursor",
)
vscode_dir = (
    home / "Library/Application Support/Code/User"
    if (home / "Library/Application Support/Code/User").exists()
    else home / ".config/Code/User"
)
patch_json(
    vscode_dir / "mcp.json",
    "servers",
    {"type": "http", "url": url, "headers": {"Authorization": f"Bearer {tok}", "X-Hub-Client": "vscode"}},
    "VS Code",
)

codex = home / ".codex/config.toml"
if codex.exists():
    backup(codex)
    raw = codex.read_text(encoding="utf-8")
    raw = re.sub(r"(?ms)\r?\n?\[mcp_servers\.swarm-hub\].*?(?=\r?\n\[|\Z)", "", raw).rstrip()
    raw += f'\n\n[mcp_servers.swarm-hub]\nurl = "{url}"\nhttp_headers = {{ Authorization = "Bearer {tok}", "X-Hub-Client" = "codex" }}\n'
    codex.write_text(raw, encoding="utf-8")
    configured.append(f"Codex ({codex})")

for oc in (home / ".config/opencode/opencode.jsonc", home / ".config/opencode/opencode.json"):
    if oc.exists():
        backup(oc)
        raw = oc.read_text(encoding="utf-8")
        if re.search(r'"swarm-hub"\s*:', raw):
            configured.append(f"OpenCode (ya configurado: {oc})")
        else:
            entry = (
                '    "swarm-hub": {\n'
                '      "type": "remote",\n'
                f'      "url": "{url}",\n'
                f'      "headers": {{ "Authorization": "Bearer {tok}", "X-Hub-Client": "opencode" }},\n'
                '      "enabled": true\n'
                '    },\n'
            )
            new, n = re.subn(r'("mcp"\s*:\s*\{\r?\n)', r'\1' + entry, raw, count=1)
            if n:
                oc.write_text(new, encoding="utf-8")
                configured.append(f"OpenCode ({oc})")
        break

print("\n=== Swarm Hub configurado ===")
if configured:
    for c in configured:
        print(f"  [OK] {c}")
else:
    print("  No se detectaron apps locales; usa ChatGPT Actions con https://aldoaitor.casaarias.eu/v1/openapi.json")
PY

if command -v claude >/dev/null 2>&1; then
  claude mcp remove --scope user swarm-hub >/dev/null 2>&1 || true
  if claude mcp add --transport http --scope user swarm-hub "$URL" \
      --header "Authorization: Bearer $TOKEN" \
      --header "X-Hub-Client: claude-code" >/dev/null 2>&1; then
    echo "  [OK] Claude Code CLI"
  fi
fi

echo
echo "=== Toolchain de Roblox ==="
for t in git rokit wally stylua selene rojo luau; do
  if command -v "$t" >/dev/null 2>&1; then
    echo "  [OK] $t"
  else
    echo "  [FALTA] $t"
  fi
done
echo
echo "Reinicia tus apps de IA para cargar swarm-hub."
echo "Panel visual: https://aldoaitor.casaarias.eu/ui"
