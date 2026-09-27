# Plans — index and status

| # | Plan | What it delivers | Status |
|---|---|---|---|
| 1 | `2026-09-27-framework-kernel` | Pure kernel (`core`), realm runners (`platform`), test harness and `scripts/verify.sh` | done |
| 2 | `2026-09-27-framework-game-generator` | `scripts/new-game.sh` generator, its end-to-end shell spec, `docs/guides/how-to-create-a-game.md` | done |
| 3 | `2026-09-27-framework-feedback-hud` | `capabilities/Feedback` (HUD + toasts), optional realm capability parts | done |

## Plan series (written: 1–4; pending: 5–8)

| # | Plan | What it will deliver |
|---|---|---|
| 4 | `2026-09-27-framework-world` | **Procedural world**: `Worldgen` (deterministic chunks streamed around the players for an endless world, or a bounded area) + `Environment` (lighting, sky, day/night) |
| 5 | `framework-data-progression` | `capabilities/Persistence` + `Economy` + `Progress` + `Reward` + `Collectables`; migrate the data layer |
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

## Plan 3 — execution notes

Deviations from the written plan (each with its reason):

- The plan's client sketch (Task 4) had two bugs — a broken `setStat` and a toast loop that stored labels
  on the returned API and used an invalid `for ... in api`. Fixed in the plan before execution: the public
  API stays `{ notify, setStat }` and the internals live in closures.
- The plan's `Toasts` test asserted an "oldest expires first" ordering that is false when toasts are pushed
  back-to-back; rewritten with staggered pushes (`tick` between them).
- `capabilities/Feedback/client/init.lua` is the capability's entry point, so the folder maps to the
  `Feedback` instance Rojo expects.
- `luau-analyze` narrows `configured` to `table` after the type check in `Panel`, so the row loop needed an
  explicit `configured :: { any }` cast. That landed in a follow-up commit because the first Task 3 commit
  happened while the gate was red: a `./scripts/verify.sh | tail` pipeline masked the gate's exit code.
  From then on the gate's own exit code is checked.
- **`ui/Hud` and the Orb Rush HUD migration were not done here.** `Feedback` owns the HUD per the spec's
  catalog, and Orb Rush only gains a framework host at the cutover (Plan 7); building a separate `ui/Hud`
  now would duplicate `Feedback`'s panel.

The final fresh-context review found **1 Critical** plus Importants; all fixed in one commit
(`fix(feedback): resolve a capability in a realm where it has no part`):

- **Critical:** Rojo maps a capability's `shared/` **directory** to a Folder, so a capability with no realm
  part resolved to nothing in both realms and the server boot died — exactly the Review Focus #1 case. A
  capability now needs a **`shared/init.lua` descriptor** (`Id`, `Depends`, `Priority`), which makes the
  mapped node a ModuleScript; the generator requires it and the guide documents it. Verified on a built
  place: the node is a `ModuleScript`.
- The panel spec did not validate colour channels (types or range); the toast `LayoutOrder` went stale once
  the queue was full; and the client leaked its HUD and refresh loop on a second `Init` (it now implements
  `Destroy` and tears the previous HUD down first).

