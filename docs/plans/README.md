# Plans — index and status

| # | Plan | What it delivers | Status |
|---|---|---|---|
| 1 | `2026-09-27-framework-kernel` | Pure kernel (`core`), realm runners (`platform`), test harness and `scripts/verify.sh` | done |
| 2 | `2026-09-27-framework-game-generator` | `scripts/new-game.sh` generator, its end-to-end shell spec, `docs/guides/how-to-create-a-game.md` | done |

## Pending plan series (planned, not written yet)

| # | Plan | What it will deliver |
|---|---|---|
| 3 | `framework-feedback-hud` | `capabilities/Feedback` + `ui/Hud`; migrate the HUD |
| 4 | `framework-world` | `capabilities/Worldgen` + `Environment` + `Collectables`; automatic map; migrate the world |
| 5 | `framework-data-progression` | `capabilities/Persistence` + `Economy` + `Progress` + `Reward`; migrate the data layer |
| 6 | `framework-shop-monetization` | `capabilities/Shop` + `Monetization` + `Analytics` |
| 7 | `framework-orb-rush-cutover` | Remove the legacy `src/{shared,server,client}` trees and finish the migration |
| 8 | `framework-publishing-storefront` | `scripts/publish` + `scripts/storefront`: publish the place version, push name/description, generate + upload the **game icon and thumbnails**, badges (Open Cloud; endpoints in spec §8.1) |

## Plan 1 — execution notes

The plan was executed task by task with TDD; every task ends in a commit and the ledger's completion
line. Deviations from the written plan (each with its reason):

- `Capability.Definition` became **`Capability.Composition`** (Id/Depends/Priority) plus **`Part`**
  (Composition + Init/Start/Destroy). The plan's type omitted Init/Start, so the runners failed
  `--!strict`; the spec's §5.1 contract is the authority.
- Boot orchestration was extracted into the pure **`Capability.boot(parts, context)`**; the realm runners
  only load modules. That makes the failure-isolation rule testable headlessly.
- Rojo resolves `$path` **relative to the project file**, so `projects/*.project.json` refers to sources
  as `../src/...` (the plan's inline JSON used repo-root paths and did not build).
- `verify.sh` prefers the direct Aftman rojo binary over the broken `~/.aftman/bin/rojo` shim, creates
  `build/` before building, and gained a `luau-analyze` step over the pure trees (which caught two real
  strict errors the old gate could not see).
- `Config.resolve` uses `table.clone` to satisfy Selene's `manual_table_clone` lint.

Deferred minors (not fixed, listed for a later pass): `Players.start()` idempotency and `CharacterAdded`
for players already in game; `platform/server/Remotes` reusing a same-named child without an `IsA` class
check; `Signal.fire` snapshot semantics vs `RBXScriptSignal`; `selene src/` not linting `tests/`;
`MODULES.md`'s link to `docs/guides/how-to-create-a-game.md` was **resolved in Plan 2** (the guide exists).

## Plan 2 — execution notes

Deviations from the written plan (each with its reason):

- The plan's shell-spec helper captured `$?` outside the command it meant to test; the two exit-code
  checks take the exit code as an explicit argument instead.
- The end-to-end spec creates and removes a **fixture capability** (`ZzTestCap`), because no capability
  exists in the repo until Plan 3; the plan named `Feedback`.
- The generated Rojo project needs `"$className": "Folder"` on each `Games` container: Rojo requires a
  container node to declare a class or a path, and the plan's generator omitted it (the end-to-end build
  check caught it).
- The plan's manual inspection step used `Feedback`; it was done with the fixture capability instead.

The final fresh-context review found **no Critical and four Important** items, all fixed in one commit
(`fix(tooling): emit slug game folders and stylua-clean manifests`): the manifest of a zero-capability
game broke `stylua --check`; the generated project with a capability was never built (and the fixture
lacked the realm folders); the spec's rojo detection could silently skip the build checks; and the game
folder was `src/games/<Name>` instead of the spec's kebab-case `src/games/<slug>`.

