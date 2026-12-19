"""Shared Hub installer. Python 3.11+, standard library only."""
import argparse
from getpass import getpass
import json
from urllib import request
from http.client import HTTPException
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
import uuid

HERE = Path(__file__).resolve().parent
SERVER = "swarm-hub"
URL = "https://aldoaitor.casaarias.eu/mcp"


def object_pairs(items):
    result = dict(items)
    if len(result) != len(items):
        raise ValueError("duplicate key")
    return result


def jsonc_set(raw, keys, value):
    """Mask comments and trailing commas without moving offsets in the original text."""
    tokens = r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/'
    clean = re.sub(tokens, lambda m: m[0] if m[0][0] == '"' else " " * len(m[0]), raw, flags=re.S)
    clean = re.sub(r'"(?:\\.|[^"\\])*"|,(?=\s*[\]}])',
                   lambda m: " " if m[0] == "," else m[0], clean)
    decoder = json.JSONDecoder(object_pairs_hook=object_pairs)
    decoder.decode(clean)

    def skip(i):
        return i + len(clean[i:]) - len(clean[i:].lstrip())

    pos = skip(0)
    for depth, key in enumerate(keys):
        if clean[pos] != "{":
            raise ValueError("expected object")
        start = pos + 1
        i = skip(start)
        while clean[i] != "}":
            name, end = decoder.raw_decode(clean, i)
            pos = skip(skip(end) + 1)
            _, end = decoder.raw_decode(clean, pos)
            if name == key:
                if depth == len(keys) - 1:
                    return raw[:pos] + json.dumps(value, ensure_ascii=False) + raw[end:]
                break
            i = skip(end)
            if clean[i] == ",":
                i = skip(i + 1)
        else:
            for child in reversed(keys[depth + 1:]):
                value = {child: value}
            item = json.dumps(key) + ": " + json.dumps(value, ensure_ascii=False)
            return raw[:start] + item + ("," if clean[skip(start)] != "}" else "") + raw[start:]


def codex_config(raw, url, headers):
    before = tomllib.loads(raw)
    existing = before.setdefault("mcp_servers", {}).setdefault(SERVER, {})
    if any(k in existing for k in ("command", "bearer_token_env_var", "env_http_headers")):
        raise ValueError("conflicting transport")
    existing["url"] = url
    existing.setdefault("http_headers", {}).update(headers)
    pattern = r'(?m)^[ \t]*\[mcp_servers\.(?:swarm-hub|"swarm-hub")\s*\][^\n]*'
    section = re.search(pattern, raw)
    if section is None:
        raw = raw.rstrip() + "\n\n[mcp_servers.swarm-hub]\n"
        section = re.search(pattern, raw)
    start = section.end()
    following = re.search(r"(?m)^[ \t]*\[", raw[start:])
    end = start + following.start() if following else len(raw)
    body = re.sub(r"(?m)^[ \t]*(url|http_headers)\s*=[^\n]*\n?", "", raw[start:end])
    entries = ", ".join(json.dumps(k) + " = " + json.dumps(v)
                        for k, v in existing["http_headers"].items())
    updated = (raw[:start] + "\nurl = " + json.dumps(url) + "\nhttp_headers = { " +
               entries + " }\n" + body.lstrip("\n") + raw[end:])
    if tomllib.loads(updated) != before:
        raise ValueError("unsupported TOML layout")
    return updated


def targets(home):
    config = Path(os.getenv("XDG_CONFIG_HOME") or home / ".config")
    code = Path(os.getenv("APPDATA") or config) / "Code/User"
    if sys.platform == "darwin":
        code = home / "Library/Application Support/Code/User"
    profiles = [home / ".gemini" / folder / "mcp_config.json"
                for folder in ("config", "antigravity", "antigravity-ide")]
    for path in [p for p in profiles if p.exists()] or [profiles[1]]:
        if path.parent.is_dir():
            yield path, "antigravity", "mcpServers", {}
    for path, client, key, settings in [
        (code / "mcp.json", "vscode", "servers", {"type": "http"}),
        (home / ".cursor/mcp.json", "cursor", "mcpServers", {}),
        (home / ".codex/config.toml", "codex", None, {}),
        (home / ".claude.json", "claude-code", "mcpServers", {"type": "http"}),
    ]:
        if path.is_file() or (path.parent.is_dir() and client != "claude-code"):
            yield path, client, key, settings
    folder = config / "opencode"
    if folder.is_dir():
        paths = [p for p in (folder / "opencode.jsonc", folder / "opencode.json") if p.exists()]
        for path in paths or [folder / "opencode.json"]:
            yield path, "opencode", "mcp", {"type": "remote", "enabled": True}


def save(path, old, updated):
    temp = None
    try:
        with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as out:
            temp = Path(out.name)
            out.write(updated.encode())
        if path.exists():
            if path.read_bytes() != old:
                raise ValueError("file changed")
            backup = path.with_name(path.name + ".bak-" + uuid.uuid4().hex)
            with backup.open("xb") as out:
                backup.chmod(0o600)
                out.write(old)
        elif old:
            raise ValueError("file removed")
        os.replace(temp, path)
    finally:
        if temp:
            temp.unlink(missing_ok=True)


class NoRedirect(request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def verify_account(url, token):
    req = request.Request(url.removesuffix("/mcp") + "/v1/me",
                          headers={"Authorization": "Bearer " + token, "X-Hub-Client": "setup",
                                   "User-Agent": "Aura67HubSetup/3.10"})
    try:
        with request.build_opener(NoRedirect).open(req, timeout=12) as res:
            data = json.load(res)
        if data.get("repo") == "Aitooor/Roblox" and data.get("actor") in ("aitor", "aldo"):
            return data["actor"]
    except (HTTPException, OSError, ValueError, AttributeError):
        pass
    sys.exit("Cannot verify Hub identity. No profiles changed.")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--actor", choices=["aitor", "aldo"], default=os.getenv("SWARM_HUB_ACTOR"))
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--no-sync", action="store_true")
    args = parser.parse_args()
    url = os.getenv("SWARM_HUB_URL") or URL
    if url != URL and not re.fullmatch(r"http://127\.0\.0\.1:\d+/mcp", url):
        sys.exit("Unexpected Hub endpoint")
    token = ""
    if args.actor:
        if args.actor not in ("aitor", "aldo"):
            sys.exit("Unknown account")
        source = HERE.parent / ".local/hub-tokens" / (args.actor + ".token")
        if source.is_file():
            token = source.read_text(encoding="utf-8-sig").strip()
    if not token:
        token = os.getenv("SWARM_HUB_TOKEN", "").strip()
    if not token:
        token = getpass("Personal Hub token: ").strip()
    if not re.fullmatch("hub_[0-9a-f]{64}", token):
        sys.exit("Invalid token format")
    identity = verify_account(url, token)
    if args.actor and identity != args.actor:
        sys.exit("The token belongs to a different account. No profiles changed.")
    print("Verified Aitooor/Roblox account:", identity)
    errors = 0
    count = 0
    for path, client, key, settings in targets(Path.home()):
        count += 1
        try:
            if path.is_symlink():
                raise ValueError("symlink")
            old = path.read_bytes() if path.exists() else b""
            raw = old.decode("utf-8-sig")
            headers = {"Authorization": "Bearer " + token, "X-Hub-Client": client}
            if key:
                settings["serverUrl" if client == "antigravity" else "url"] = url
                updated = raw if raw.strip() else "{}\n"
                for k, v in settings.items():
                    updated = jsonc_set(updated, [key, SERVER, k], v)
                for k, v in headers.items():
                    updated = jsonc_set(updated, [key, SERVER, "headers", k], v)
            else:
                updated = codex_config(raw, url, headers)
            if updated != raw and not args.dry_run:
                save(path, old, updated)
            print(client, "unchanged" if updated == raw else "preview" if args.dry_run else "updated")
        except (ValueError, TypeError, OSError, AttributeError, IndexError):
            print(client, "configuration not updated. Check format and permissions.", file=sys.stderr)
            errors += 1
    if not count:
        print("No client profiles found. Open your client first or use GPT Actions.")
    print("Missing tools:", ", ".join(x for x in ["git", "rokit", "wally", "stylua", "selene",
                                                   "rojo", "luau"] if not shutil.which(x)) or "none")
    if not errors and not args.no_sync and not args.dry_run:
        os.environ.pop("SWARM_HUB_TOKEN", None)
        flags = ["--install"] if sys.platform == "win32" else []
        if subprocess.call([sys.executable, "-I", HERE / "git-sync.py", *flags], cwd=HERE.parent):
            sys.exit("Git sync setup failed. Check origin and credentials.")
        if not flags:
            print("For continuous sync, run python3 -I scripts/git-sync.py --watch")
    if errors:
        sys.exit(1)


if __name__ == "__main__":
    main()
