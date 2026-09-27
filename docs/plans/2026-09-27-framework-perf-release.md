# Roblox GameFramework — Frame Budget, Lifecycle & Release

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Close the deferred minors that touch the running game — the collectables write a `CFrame` per orb per frame, nothing implements `Destroy`, and the world seed is a constant in code — and then ship the lot: install the pinned toolchain (which brings `luau-lsp`, the one check the gate currently skips) and cut the repo's first release.

**Architecture:** No new capability: this is a quality pass over the ones that exist. The animation moves from every frame to a bounded rate and only for the orbs a player can see; the capabilities that open a loop or a connection learn to stop and clean up; the seed becomes config. The release is the project's own versioning (`wally.toml` + `CHANGELOG.md` + a tag), driven by the ecosystem's `release.mjs`.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, Rokit (pinned toolchain), the framework from Plans 1–12.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§12 performance budget, §5.4 lifecycle — `Destroy`, §7 config)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees stay pure and pass `luau-analyze`; a pure module never `require`s another (inject).
- **Performance by default (spec §12):** nothing spends frame time unless it is seen. A loop over every
  instance in the world, every frame, is the thing this plan exists to remove.
- Numbers live in config: the animation rate, the animation radius and the seeds are data.
- A capability that starts a loop or opens a connection must be able to stop it: `Destroy` is part of the
  contract from Plan 3 and is honoured here.
- **The toolchain install is a system change:** `rokit` is installed with Homebrew (free, reversible) and the
  pinned binaries land in the toolchain's own directory, never in the repo. `.rokit/` goes in `.gitignore`.
- **Nothing destructive without a backup:** the release runs on a clean, pushed tree (`release.mjs` refuses
  otherwise), and the tag is what makes the state recoverable.
- Zero cost, zero manual work and server authority are untouched.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **An orb far from every player** → not animated, and neither is the world scanned more often than the
   configured rate, so a big world costs the same as a small one (Task 1).
2. **A capability torn down** → its loop stops and its instances go, so a `Destroy` leaves nothing behind
   (Task 1).
3. **The same seed in two servers** → the same world, and a different seed in config gives a different one,
   which is what makes the seed a setting rather than a constant (Task 1).
4. **A release on a dirty tree** → refused by the release tool instead of tagging work nobody has pushed
   (Task 2).
5. **A missing tool in the gate** → still a warning for the optional ones, but `luau-lsp` — the only check
   that type-checks the realm halves — is installed and therefore runs (Task 2).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Collectables/server/init.lua` | Animates at a rate, only near players; seeds from config; implements `Destroy`. |
| `src/framework/capabilities/Worldgen/server/init.lua` | Seed from config; stops its sweep and clears its chunks on `Destroy`. |
| `src/framework/capabilities/Environment/server/init.lua` | Disconnects its `Heartbeat` on `Destroy`. |
| `src/framework/capabilities/DailyRewards/server/init.lua` | Disconnects its claim connection on `Destroy`. |
| `.gitignore`, `scripts/verify.sh` | `.rokit/` ignored; `luau-lsp` available so the gate type-checks. |
| `wally.toml`, `CHANGELOG.md` | The version and its history; the tag is cut from them. |

---

### Task 1: Frame budget, lifecycle and seeds

**Files:** modify the four server parts; test `tests/capabilities/CollectablesPlan.spec.luau` (extend with the
seed) — the rest binds Instances and is verified by the gate and the reviewer.

**Interfaces:** `Collectables`'s config gains `Seed` (number, default `20260927`), `AnimationSeconds`
(number, default `0.1`) and `AnimationRadius` (number, default `200`); `Worldgen`'s config gains `Seed`
(same default). Every one of the four parts gains `Destroy` where it owns a loop or a connection.

- [ ] **Step 1: Say what the seed means in the pure layout.** `Layout.chunk(spec, seed, …)` already takes the
  seed as an argument; what is missing is a tested statement that a config seed reaches it. Append to
  `tests/capabilities/WorldgenLayout.spec.luau`:

```lua
-- The seed is data: two different seeds give two different worlds, and that is what a
-- game changes to get a new one.
local first = Layout.chunk({ ChunkSize = 256 }, 1, 4, 4, HELPERS)
local second = Layout.chunk({ ChunkSize = 256 }, 2, 4, 4, HELPERS)
Assert.isTrue(first.Platforms[1].X ~= second.Platforms[1].X, "the seed decides the world")
Assert.equal(first.Seed, Util.hash(1, 4, 4), "the plan reports the chunk seed it used")
```

- [ ] **Step 2: Run it and verify it fails or passes for the right reason.** If it passes, the assertion is
  still worth keeping: it is the seed contract the config will rely on.

- [ ] **Step 3: Read the seeds from config.** In `Collectables/server/init.lua` and `Worldgen/server/init.lua`,
  replace the `local SEED = 20260927` constant with a resolved setting:

```lua
local function seedFrom(settings: any): number
    local seed = settings.Seed
    if seed == nil then
        return DEFAULT_SEED
    end
    if type(seed) ~= "number" or seed ~= seed then
        error("Seed must be a number", 2)
    end
    return seed
end
```

- [ ] **Step 4: Bound the animation.** In `Collectables/server/init.lua`, the `Heartbeat` loop becomes a
  bounded-rate loop that only touches the orbs a player is near:

```lua
function Collectables.Start(_ctx: any, api: any)
    task.spawn(function()
        while api.running do
            task.wait(api.animationSeconds)
            local roots: { Vector3 } = {}
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    roots[#roots + 1] = root.Position
                end
            end
            if #roots == 0 then
                continue
            end

            local reach = api.animationRadius
            local now = os.clock()
            for _, record in ipairs(api.items) do
                for _, position in ipairs(roots) do
                    if (position - record.base).Magnitude <= reach then
                        local bob = math.sin(now * 2 + record.phase) * 0.6
                        record.part.CFrame = CFrame.new(record.base + Vector3.new(0, bob, 0))
                        break
                    end
                end
            end
        end
    end)
end
```

  The animation no longer runs every frame and no longer touches an orb nobody can see: a world of a thousand
  orbs costs what the player's surroundings cost. Keep the `Heartbeat` connection out of it, and drop the
  unused `RunService` import if it is no longer needed.

- [ ] **Step 5: Make the phase deterministic.** In `makeOrb`, take the phase from the caller
  (`where.Phase`) instead of `#items * 1.7`, so a rebuilt chunk animates the same way. The chunk caller
  passes the placement index, the disc caller passes the item index.

- [ ] **Step 6: Implement `Destroy` where a loop or a connection is owned.**
  - `Collectables`: `api.running = false`, destroy every orb and prompt, clear the maps.
  - `Worldgen`: `api.running = false` (add the flag to the sweep's `while`), destroy the chunk folders.
  - `Environment`: keep the `Heartbeat` connection in the API and disconnect it.
  - `DailyRewards`: keep the `loaded` connection in the API and disconnect it.

- [ ] **Step 7: Run the gate** (read its **exit code**), build the game, and commit —
  `git add src/framework/capabilities && git commit -m "perf(framework): bound the orb animation and let every loop be torn down"`

---

### Task 2: The pinned toolchain and the first release

**Files:** modify `.gitignore`, `scripts/verify.sh`, `CHANGELOG.md`, `wally.toml` (via the release tool).

- [ ] **Step 1: Install the pinned toolchain.** `rokit.toml` already pins rojo, wally, selene, stylua and
  **luau-lsp**; what is missing is rokit itself. Homebrew installs it (free, reversible), and `rokit install`
  fetches exactly the pinned versions into the toolchain's own directory:

```bash
brew install rokit          # if it is not already there
rokit install               # the versions rokit.toml pins
```

  Expected: `rokit --version` answers, and `luau-lsp --version` does too. If Homebrew has no network or no
  rokit formula, stop here, say so, and skip to the release: the gate already works with the Homebrew stylua
  and selene and the Aftman rojo, and `luau-lsp` stays a skipped check.

- [ ] **Step 2: Keep the toolchain out of the repo.** `.rokit/` (the project's shims, if `rokit install`
  created them) goes in `.gitignore`, like `build/` and `Packages/`.

- [ ] **Step 3: Let the gate type-check.** With `luau-lsp` present, `scripts/verify.sh`'s existing
  `luau-lsp analyze` step stops being a skip and starts running over `src/`. Run it, and fix whatever it
  finds — this is the check that type-checks the realm halves the analyser cannot see.

- [ ] **Step 4: Run the whole gate** and read its exit code:
  `./scripts/verify.sh`. Expected: `VERIFY OK`, with the `luau-lsp` line no longer saying "skip".

- [ ] **Step 5: Write the changelog entry the release will name.** `CHANGELOG.md` already has an
  `## [Unreleased]` section with the whole framework in it; that is what becomes the first release's notes.

- [ ] **Step 6: Cut the release.** The ecosystem's tool bumps the version, dates the changelog, commits,
  tags, pushes and opens the GitHub release — and refuses a dirty or unpushed tree:

```bash
node /Applications/Aitor/OpenCode/scripts/release.mjs repo /Applications/Aitor/Roblox major --commit --tag --push --release
```

  **Major**, because the first release of a framework whose layout broke away from the scaffold it started as
  (the legacy `src/{shared,server,client}` trees are gone) is not a patch. Expected: `wally.toml` reads
  `1.0.0`, the tag `v1.0.0` exists on the remote, and the release page carries the changelog.

- [ ] **Step 7: Verify the tag and the version are the ones that shipped.**

```bash
git tag --list | tail -3
grep version wally.toml
gh release view v1.0.0 --json tagName,name,url
```

- [ ] **Step 8: Record it.** `docs/plans/README.md` (Plan 13 done + notes) and `MODULES.md` if anything
  changed. Commit `docs: close plan 13`.

---

## Self-Review

**Spec coverage:** §12 (the frame budget: a loop per instance per frame becomes a bounded-rate loop over what
a player can see), §5.4 (`Destroy` honoured by the capabilities that own a loop or a connection), §7 (the
seed, the rate and the radius are config). The release is the project's own versioning (§7 of the global
norms: a code repo keeps its native version, its changelog and its tag).

**Placeholder scan:** no TBD/TODO. Task 2's toolchain step has an explicit "if it is not there, say so and
skip" branch, because installing a system tool is the one step that can fail for a reason that is not the
code's fault.

**Type consistency:** the new settings are read by the same `settingsFrom` pattern the capabilities already
use; `api.running`, `api.animationSeconds`, `api.animationRadius` and `api.phase` are the fields `Start` reads
and `Destroy` clears, so both halves of the lifecycle agree on the contract.

**Review Focus:** an orb nobody can see, a torn-down capability, a configured seed (Task 1), a dirty-tree
release and the `luau-lsp` gate (Task 2).
