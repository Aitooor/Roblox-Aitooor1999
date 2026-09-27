# Roblox GameFramework — Game Generator & Guide Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make creating a game a **single command** (`scripts/new-game.sh <Name> [Capability...]`) that writes a complete, bootable game skeleton (folder + manifest + realm hosts + Rojo project) on top of the framework, and document the recipe.

**Architecture:** The generator is a bash script (same tooling language as `scripts/verify.sh`, no new toolchain dependency) that emits the four artefacts a game needs and refuses to touch an existing game. Because a game's Rojo project must map **per realm** (a capability's `server`/`client` code must never land in `ReplicatedStorage`) and Rojo resolves `$path` relative to the project file, the project is generated, never hand-written.

**Tech Stack:** bash, Rojo, the framework from Plan 1 (`core/Capability`, `platform/*/Runner`).

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§3.9 zero manual work, §5 contract, §7 layout + generator)

## Global Constraints

- Zero manual work: the generator writes everything a new game needs; nothing is created by hand.
- Everything the framework requires holds: `--!strict`, English code/comments/docs, Conventional Commits,
  4-space indent, double quotes.
- Capability ids are PascalCase and equal their folder name under `src/framework/capabilities/`.
- A game's Rojo project uses `../src/...` paths (Rojo resolves `$path` relative to the project file).
- The generator never overwrites: an existing `src/games/<Name>` or `projects/<slug>.project.json` is an error.
- No `sleep`/wait loops in tooling; deterministic output (no timestamps in generated files).
- Do not modify the existing Orb Rush code or `projects/orb-rush.project.json` in this plan.

## Review Focus

Failure modes this plan's tooling will meet and no happy-path run covers (each gets a test in the owning task):

1. **An unknown capability id** passed to the generator → it errors naming the capability instead of generating a project that will not boot (Task 2).
2. **Running twice** (or on an existing game) → it refuses and changes nothing, so it cannot clobber a game (Task 2).
3. **A game with zero capabilities** → the generated project is still valid JSON and builds (Task 2).
4. **A generated project with a misspelled framework path** → `rojo build` fails, so the generator cannot ship a broken mapping (Task 2).
5. **A malformed game name** (`orb rush`, `orb-rush`, `123`) → rejected with a clear message before writing anything (Task 2).

---

## File Structure

| Path | Responsibility |
|---|---|
| `scripts/new-game.sh` | Generator: validates, then writes the game manifest, both hosts and the Rojo project. |
| `tests/scripts/new-game.spec.sh` | End-to-end test of the generator (in a temp game, cleaned up), including the failure modes. |
| `scripts/verify.sh` | Extended to run `tests/**/*.spec.sh` as well as the Luau specs. |
| `docs/guides/how-to-create-a-game.md` | The recipe: compose capabilities, generate, run, verify, publish. |
| `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Index and history updates. |

---

### Task 1: Run shell specs from the verification gate

**Files:**
- Modify: `scripts/verify.sh`

**Interfaces:**
- Consumes: nothing.
- Produces: `./scripts/verify.sh` runs every `tests/**/*.spec.sh` with `bash`, failing the gate on a non-zero exit.

- [ ] **Step 1: Add the failing test**

Create `tests/scripts/placeholder.spec.sh`:

```bash
#!/usr/bin/env bash
# Temporary scaffolding removed by Task 2; it only proves the gate runs shell specs.
set -euo pipefail
echo "placeholder shell spec ran"
```

- [ ] **Step 2: Run the gate to verify it does not run shell specs yet**

Run: `./scripts/verify.sh`
Expected: `VERIFY OK` — and **no** `placeholder shell spec ran` line, because the gate only runs `*.spec.luau`.

- [ ] **Step 3: Extend the gate**

In `scripts/verify.sh`, after the `pure tests` block, add:

```bash
if command -v bash >/dev/null 2>&1; then
    step "shell specs"
    while IFS= read -r spec; do
        echo "--- $spec"
        bash "$spec" || fail=1
    done < <(find tests -name '*.spec.sh' | sort)
fi
```

- [ ] **Step 4: Run the gate to verify it now runs them**

Run: `./scripts/verify.sh`
Expected: files list includes `--- tests/scripts/placeholder.spec.sh` followed by `placeholder shell spec ran`, then `VERIFY OK`.

- [ ] **Step 5: Commit**

```bash
git add scripts/verify.sh tests/scripts/placeholder.spec.sh
git commit -m "test: run shell specs from the verification gate"
```

---

### Task 2: The game generator

**Files:**
- Create: `scripts/new-game.sh`
- Create: `tests/scripts/new-game.spec.sh`
- Delete: `tests/scripts/placeholder.spec.sh`

**Interfaces:**
- Consumes: the framework layout from Plan 1 (`src/framework/{core,platform}`, `platform/{server,client}/Runner.lua` with `startServer`/`startClient`).
- Produces: `scripts/new-game.sh <Name> [Capability...]`, which writes
  `src/games/<Name>/{shared/Game.lua,server/Bootstrap.server.lua,client/Bootstrap.client.lua}` and
  `projects/<Name-in-kebab>.project.json`.

- [ ] **Step 1: Write the failing test**

Create `tests/scripts/new-game.spec.sh`:

```bash
#!/usr/bin/env bash
# End-to-end test of scripts/new-game.sh. It generates throwaway games named
# ZzTestGame and removes every artefact afterwards, so a green run leaves no
# trace in the repo.
set -uo pipefail
cd "$(dirname "$0")/../.."

NAME="ZzTestGame"
GAME_DIR="src/games/$NAME"
PROJECT="projects/zz-test-game.project.json"
fail=0

cleanup() {
    rm -rf "$GAME_DIR" "$PROJECT"
}
trap cleanup EXIT
cleanup

check() { # $1 = label, $2 = condition result (0 = ok)
    if [ "$2" -eq 0 ]; then
        echo "ok   $1"
    else
        echo "FAIL $1"
        fail=1
    fi
}

# A capability-free game must still generate a valid, buildable project.
scripts/new-game.sh "$NAME" >/dev/null
check "manifest written" "$([ -f "$GAME_DIR/shared/Game.lua" ]; echo $?)"
check "server host written" "$([ -f "$GAME_DIR/server/Bootstrap.server.lua" ]; echo $?)"
check "client host written" "$([ -f "$GAME_DIR/client/Bootstrap.client.lua" ]; echo $?)"
check "project written" "$([ -f "$PROJECT" ]; echo $?)"

ROJO="${ROJO:-}"
if [ -z "$ROJO" ] && [ -x "$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo" ]; then
    ROJO="$HOME/.aftman/tool-storage/rojo-rbx/rojo/7.5.1/rojo"
fi
if [ -n "$ROJO" ]; then
    mkdir -p build
    "$ROJO" build "$PROJECT" -o "build/$NAME.rbxlx" >/dev/null 2>&1
    check "generated project builds" "$?"
fi

# Running twice must refuse and change nothing.
scripts/new-game.sh "$NAME" >/dev/null 2>&1
check "refuses to overwrite an existing game" "$([ "$?" -ne 0 ]; echo $?)"

# An unknown capability must be rejected and write nothing.
rm -rf "$GAME_DIR" "$PROJECT"
scripts/new-game.sh "$NAME" NoSuchCapability >/dev/null 2>&1
check "rejects an unknown capability" "$([ "$?" -ne 0 ]; echo $?)"
check "wrote nothing on rejection" "$([ ! -e "$GAME_DIR" ] && [ ! -e "$PROJECT" ]; echo $?)"

# A malformed name must be rejected.
scripts/new-game.sh "orb rush" >/dev/null 2>&1
check "rejects a malformed name" "$([ "$?" -ne 0 ]; echo $?)"

if [ "$fail" -ne 0 ]; then
    echo "new-game tests FAILED"
    exit 1
fi
echo "new-game tests passed"
```

- [ ] **Step 2: Run it to verify it fails**

Run: `bash tests/scripts/new-game.spec.sh`
Expected: FAIL — `scripts/new-game.sh: No such file or directory`, and every `check` reports `FAIL`.

- [ ] **Step 3: Write the generator**

Create `scripts/new-game.sh`:

```bash
#!/usr/bin/env bash
# Generates a new game in the monorepo: its folder, manifest, realm hosts and its
# per-game Rojo project. Nothing is written by hand.
#
# Usage: scripts/new-game.sh <Name> [Capability...]
#   Name        PascalCase game name and folder (e.g. OrbRush)
#   Capability  capability ids this game composes (e.g. Feedback Monetization)
set -euo pipefail
cd "$(dirname "$0")/.."

NAME="${1:-}"
if [ -z "$NAME" ]; then
    echo "usage: scripts/new-game.sh <Name> [Capability...]" >&2
    exit 2
fi
shift

CAPABILITIES=()
while [ "$#" -gt 0 ]; do
    CAPABILITIES[${#CAPABILITIES[@]}]="$1"
    shift
done

if ! printf '%s' "$NAME" | grep -Eq '^[A-Z][A-Za-z0-9]*$'; then
    echo "error: <Name> must be PascalCase, letters and digits only (e.g. OrbRush)" >&2
    exit 2
fi

SLUG="$(printf '%s' "$NAME" | sed -E 's/([a-z0-9])([A-Z])/\1-\2/g' | tr '[:upper:]' '[:lower:]')"
GAME_DIR="src/games/$NAME"
PROJECT="projects/$SLUG.project.json"

if [ -e "$GAME_DIR" ]; then
    echo "error: $GAME_DIR already exists" >&2
    exit 1
fi
if [ -e "$PROJECT" ]; then
    echo "error: $PROJECT already exists" >&2
    exit 1
fi

if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
    for capability in "${CAPABILITIES[@]}"; do
        if [ ! -d "src/framework/capabilities/$capability" ]; then
            echo "error: capability '$capability' does not exist under src/framework/capabilities" >&2
            exit 1
        fi
    done
fi

mkdir -p "$GAME_DIR/shared" "$GAME_DIR/server" "$GAME_DIR/client" projects

# --- manifest -----------------------------------------------------------------
{
    echo "--!strict"
    echo "-- Composition: which capabilities this game uses, plus its config."
    echo ""
    echo "return {"
    echo "    Name = \"$NAME\","
    echo "    Capabilities = {"
    if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
        for capability in "${CAPABILITIES[@]}"; do
            echo "        \"$capability\","
        done
    fi
    echo "    },"
    echo "    Config = {},"
    echo "}"
} > "$GAME_DIR/shared/Game.lua"

# --- hosts --------------------------------------------------------------------
{
    echo "--!strict"
    echo "-- $NAME server host: boots the framework with this game's manifest."
    echo ""
    echo "local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")"
    echo "local ServerScriptService = game:GetService(\"ServerScriptService\")"
    echo ""
    echo "local Game = require(ReplicatedStorage.Games.$NAME.Game)"
    echo "local Runner = require(ServerScriptService.Framework.Platform.Runner)"
    echo ""
    echo "Runner.startServer(Game)"
} > "$GAME_DIR/server/Bootstrap.server.lua"

{
    echo "--!strict"
    echo "-- $NAME client host: boots the framework with this game's manifest."
    echo ""
    echo "local PlayersService = game:GetService(\"Players\")"
    echo "local ReplicatedStorage = game:GetService(\"ReplicatedStorage\")"
    echo ""
    echo "local Game = require(ReplicatedStorage.Games.$NAME.Game)"
    echo "local Runner = require(PlayersService.LocalPlayer.PlayerScripts.Framework.Platform.Runner)"
    echo ""
    echo "Runner.startClient(Game)"
} > "$GAME_DIR/client/Bootstrap.client.lua"

# --- Rojo project -------------------------------------------------------------
# Rojo resolves $path from the project file's directory, hence ../src.
# Each capability needs one entry per realm.
emit_realm_capabilities() { # $1 = realm (shared|server|client)
    local realm="$1"
    local capability
    if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
        for capability in "${CAPABILITIES[@]}"; do
            printf ',\n          "%s": { "$path": "../src/framework/capabilities/%s/%s" }' \
                "$capability" "$capability" "$realm"
        done
    fi
    printf '\n'
}

{
    printf '{\n'
    printf '  "name": "%s",\n' "$NAME"
    printf '  "tree": {\n'
    printf '    "$className": "DataModel",\n\n'

    printf '    "ReplicatedStorage": {\n'
    printf '      "$className": "ReplicatedStorage",\n'
    printf '      "Framework": {\n'
    printf '        "$className": "Folder",\n'
    printf '        "Core": { "$path": "../src/framework/core" },\n'
    printf '        "Platform": { "$path": "../src/framework/platform/shared" },\n'
    printf '        "Capabilities": {\n          "$className": "Folder"'
    emit_realm_capabilities shared
    printf '        }\n'
    printf '      },\n'
    printf '      "Games": { "%s": { "$path": "../src/games/%s/shared" } }\n' "$NAME" "$NAME"
    printf '    },\n\n'

    printf '    "ServerScriptService": {\n'
    printf '      "$className": "ServerScriptService",\n'
    printf '      "Framework": {\n'
    printf '        "$className": "Folder",\n'
    printf '        "Platform": { "$path": "../src/framework/platform/server" },\n'
    printf '        "Capabilities": {\n          "$className": "Folder"'
    emit_realm_capabilities server
    printf '        }\n'
    printf '      },\n'
    printf '      "Games": { "%s": { "$path": "../src/games/%s/server" } }\n' "$NAME" "$NAME"
    printf '    },\n\n'

    printf '    "StarterPlayer": {\n'
    printf '      "StarterPlayerScripts": {\n'
    printf '        "$className": "StarterPlayerScripts",\n'
    printf '        "Framework": {\n'
    printf '          "$className": "Folder",\n'
    printf '          "Platform": { "$path": "../src/framework/platform/client" },\n'
    printf '          "Capabilities": {\n            "$className": "Folder"'
    emit_realm_capabilities client
    printf '          }\n'
    printf '        },\n'
    printf '        "Games": { "%s": { "$path": "../src/games/%s/client" } }\n' "$NAME" "$NAME"
    printf '      }\n'
    printf '    }\n'
    printf '  }\n'
    printf '}\n'
} > "$PROJECT"

echo "created $GAME_DIR and $PROJECT"
if [ "${#CAPABILITIES[@]}" -gt 0 ]; then
    echo "capabilities: ${CAPABILITIES[*]}"
else
    echo "capabilities: (none)"
fi
```

Make it executable:

```bash
chmod +x scripts/new-game.sh
```

- [ ] **Step 4: Run the test**

Run: `bash tests/scripts/new-game.spec.sh`
Expected: every `ok` line, then `new-game tests passed` (the "generated project builds" check runs only when rojo is found).

- [ ] **Step 5: Run the generator by hand once and inspect the output**

Run:

```bash
scripts/new-game.sh ZzManualDemo Feedback
cat projects/zz-manual-demo.project.json
```

Expected: a valid project JSON whose `Capabilities` blocks contain a `Feedback` entry in **each** of the
three realms. Then undo the manual run:

```bash
rm -rf src/games/ZzManualDemo projects/zz-manual-demo.project.json
```

- [ ] **Step 6: Remove the placeholders and run the whole gate**

```bash
rm tests/scripts/placeholder.spec.sh
./scripts/verify.sh
```

Expected: `VERIFY OK`, including `--- tests/scripts/new-game.spec.sh` → `new-game tests passed`.

- [ ] **Step 7: Commit**

```bash
git add scripts/new-game.sh tests/scripts
git rm --cached tests/scripts/placeholder.spec.sh 2>/dev/null || true
git add -A tests/scripts
git commit -m "feat(tooling): add the new-game generator"
```

---

### Task 3: The how-to-create-a-game guide

**Files:**
- Create: `docs/guides/how-to-create-a-game.md`
- Modify: `MODULES.md`

**Interfaces:**
- Consumes: `scripts/new-game.sh` from Task 2.
- Produces: the written recipe linked from `MODULES.md` (which currently points at a missing file).

- [ ] **Step 1: Write the guide**

Create `docs/guides/how-to-create-a-game.md` with these sections (each concrete, no placeholders):

1. **What a game is** — a composition: which capabilities it declares, plus its own content and config.
   The framework knows no game; a game knows no other game.
2. **Generate the skeleton** — `scripts/new-game.sh <Name> [Capability...]`; what it writes, and that a
   game name is PascalCase.
3. **The manifest** — `src/games/<Name>/shared/Game.lua`: `Name`, `Capabilities`, `Config`. The registry
   validates ids and orders them by `Depends`/`Priority`; a capability not listed is not composed.
4. **The realm hosts** — `Bootstrap.server.lua` / `Bootstrap.client.lua` calling
   `Runner.startServer(Game)` / `Runner.startClient(Game)`; the registry resolves each capability's realm
   module and fails at boot with a clear message on an unknown id.
5. **The Rojo project** — generated, per realm; `../src/...` paths; why a capability's server code must
   never be mapped into `ReplicatedStorage`.
6. **What goes in a game and what does not** — table: game → content (world spec, rules, numbers, assets
   by id); framework → anything reusable, always added as a capability.
7. **Verify** — `./scripts/verify.sh` (StyLua, Selene, `luau-analyze` over the pure trees, a build per
   game project, pure tests) and that the visual playtest is the only human step.
8. **Ship** — `rojo build projects/<slug>.project.json -o build/<Name>.rbxlx` today; publishing and the
   storefront (icon, thumbnails, description) come from `scripts/publish` / `scripts/storefront`
   (spec §8.1).
9. **Checklist** — the boxes a new game must tick before it is considered done.

- [ ] **Step 2: Point MODULES.md at the guide**

`MODULES.md` already links `docs/guides/how-to-create-a-game.md`; confirm the link now resolves:

Run: `ls docs/guides/how-to-create-a-game.md`
Expected: the file exists.

- [ ] **Step 3: Verify and commit**

```bash
./scripts/verify.sh
git add docs/guides/how-to-create-a-game.md MODULES.md
git commit -m "docs: add the how-to-create-a-game guide"
```

---

### Task 4: Index and changelog

**Files:**
- Modify: `docs/plans/README.md`
- Modify: `CHANGELOG.md`

**Interfaces:**
- Consumes: nothing.
- Produces: the plan index marks Plan 2 done and the changelog records the generator.

- [ ] **Step 1: Update the plan index**

In `docs/plans/README.md`, move Plan 2 from "Pending plan series" into the completed table with a one-line
execution note (same style as Plan 1's).

- [ ] **Step 2: Update the changelog**

Under `## [Unreleased]` → `### Added` in `CHANGELOG.md`, add:

```markdown
- `scripts/new-game.sh`: generates a game (manifest, realm hosts and its per-game Rojo project) from a
  list of capabilities; `tests/scripts/new-game.spec.sh` covers it end to end.
- `docs/guides/how-to-create-a-game.md`.
```

- [ ] **Step 3: Verify and commit**

```bash
./scripts/verify.sh
git add docs/plans/README.md CHANGELOG.md
git commit -m "docs: record the game generator in the plan index and changelog"
```

---

## Self-Review

**Spec coverage (this plan's slice):** §3.9 zero manual work (the generator writes everything),
§7 generator + layout (`scripts/new-game`, per-game project, `../src/...` paths, realm mapping),
§10 documentation (`docs/guides/how-to-create-a-game.md`, `MODULES.md` link), §9 verification (the gate
runs shell specs too). Everything else in the spec belongs to Plans 3–8.

**Placeholder scan:** no TBD/TODO; every code step carries the actual code. The guide's Step 1 lists the
nine sections it must contain; each is a concrete instruction, and the writer (the executor) expands each
into prose with the real command paths from Tasks 2–3.

**Type consistency:** the generator emits exactly the tree `projects/orb-rush.project.json` already uses
(`Framework.Core`, `Framework.Platform`, `Framework.Capabilities.<Id>`, `Games.<Name>`), and the hosts
call the `startServer`/`startClient` names defined in Plan 1's `Runner`.

**Review Focus:** each of the five failure modes has a case in `tests/scripts/new-game.spec.sh` — unknown
capability, run twice, zero capabilities, generated project builds with rojo, malformed name.
