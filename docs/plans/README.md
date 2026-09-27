# Plans — index and status

| #   | Plan                                         | What it delivers                                                                                                                    | Status                       |
| --- | -------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- | ---------------------------- |
| 1   | `2026-09-27-framework-kernel`                | Pure kernel (`core`), realm runners (`platform`), test harness and `scripts/verify.sh`                                              | done                         |
| 2   | `2026-09-27-framework-game-generator`        | `scripts/new-game.sh` generator, its end-to-end shell spec, `docs/guides/how-to-create-a-game.md`                                   | done                         |
| 3   | `2026-09-27-framework-feedback-hud`          | `capabilities/Feedback` (HUD + toasts), optional realm capability parts                                                             | done                         |
| 4   | `2026-09-27-framework-world`                 | **Procedural world**: `Worldgen` (infinite chunks / bounded area) + `Environment` (lighting, day/night)                             | done                         |
| 5   | `2026-09-27-framework-data-progression`      | Data layer: `Persistence` (automatic backend), `Economy`, `Progress`, `Reward`, `Collectables`                                      | done                         |
| 6   | `2026-09-27-framework-shop-monetization`     | `Shop` (coin upgrades), `Monetization` (passes + products, once-only receipts), `Analytics`                                         | done                         |
| 7   | `2026-09-27-framework-orb-rush-cutover`      | Orb Rush becomes a framework game; the legacy trees are deleted; `capabilities/Hud` is added                                        | done                         |
| 8   | `2026-09-27-framework-publishing-storefront` | `scripts/publish.mjs` + `scripts/storefront.mjs`: publish the version, generate + upload the icon/thumbnails, push name/description | done                         |
| 9   | `2026-09-27-framework-endless-collectables`  | `Worldgen` publishes what it generates; `Collectables` follows it, so a game plays in the endless world                             | done                         |
| 10  | `2026-09-27-framework-live-data-perks`       | `Analytics` reports by itself; a Robux pass grants a passive effect                                                                 | done                         |
| 11  | `2026-09-27-framework-retention`             | `DailyRewards` (streak) and `Leaderboard` (persistent ranking)                                                                      | done                         |
| 12  | `2026-09-27-framework-audio`                 | `Audio`: an ambient loop and hooked SFX, from the free catalogue (never uploaded)                                                   | done                         |
| 13  | `2026-09-27-framework-perf-release`          | Frame budget, `Destroy` everywhere, configurable seeds, the pinned toolchain and the first release                                  | done                         |
| 14  | `2026-09-27-framework-second-game`           | A second game (`coin-rush`, a timed round) plus `capabilities/Timers` and `Collectables.reset()`                                    | done                         |
| 15  | `2026-09-27-framework-rebirth`               | `capabilities/Rebirth` (prestige) and a third game that is **pure composition**: a Simulation                                       | done                         |
| 16  | `2026-09-27-framework-player-screens`        | `capabilities/Ui`: the theme and the menu shell the player opens; the Shop/DailyRewards/Leaderboard tabs                            | in progress (tasks 1–2 done) |

## Series status

All twelve plans are written and executed. The notes below are grouped with the most recent plans first
(12 → 9) and the original series in order (1–8); each section lists that plan's deviations, its review
findings and the deferred minors.

## Plan 15 — execution notes

Deviations from the written plan (each with its reason):

- The rebirth's **decision** moved into the pure module as `Prestige.plan` (what a rebirth would
  do, or why it will not). The plan had the server deciding inline, which left "refused means
  nothing is reset" as prose instead of a test.
- `Prestige.KEEP` now holds **only the framework's own counter** (`rebirth_count`) and the balance's
  reserved name; a game declares its own records in `Rebirth.Keep`. See the Critical below.
- `Depends` dropped `Progress`: the descriptor declared it and nothing read it, so a game that
  wanted a prestige was forced to compose `Progress` as well.
- The `reborn` signal was dropped (nothing listened) and a rebirth now refreshes its listeners with a
  zero grant (`economy.add(player, 0, "rebirth")`), because `Persistence` writes are silent and the HUD
  and analytics would otherwise show stale numbers.

The final fresh-context review found **1 Critical and 5 Important**, all fixed in one commit:

- **Critical:** `Prestige.KEEP` had a **Coin Rush** counter (`rush_best`) inside the framework,
  breaking the hard rule that the framework knows no concrete game — and, worse, an allowlist cannot
  deliver "the bests the board ranks survive" for a game whose counter is not in it.
- `AutoRebirth` listened to _every_ economy change, so a **purchase** (a spend) could trigger a
  prestige and zero what the player had just bought; it now acts on **income only**.
- The server part had no test at all; with `Prestige.plan` it now does, and the pure test states
  refusal, the reset list and the multiplier. The plan's HUD claim (it would show the multiplier) was
  corrected: the HUD shows counters.

## Plan 14 — execution notes

**The "generator anomaly" was the plan's own bug, and the checks earned their keep.** Creating `coin-rush`
emitted a project missing `Shop` and `Monetization`: the command **in this plan's Task 2** listed 14
capabilities while the manifest it tells you to write declares 16. `new-game.sh` is deterministic, so it
emitted exactly what it was given. The generalised structural check found it, `--refresh` repaired it, and
the checks are now **per realm** (a capability that loses only its `server` mapping boots and does nothing,
which a name-only check cannot see) and assert the spawn is Worldgen's again. The generator needed no fix.

The final fresh-context review found **0 Critical and 7 Important**, all fixed in one commit
(`fix(coin-rush): make the round score a round score, and check every realm`):

- `Timers` had no `Destroy`, so its ticker outlived a teardown and could fire `expired` into a destroyed
  `Collectables`; `Collectables.reset()` ignored `running` and would resurrect what had been torn down. Both
  now stop, and a throwing `expired` handler no longer kills the only ticker.
- The round score was a **lifetime total** while the plan and the guide called it the best round. `Progress`
  gained `set`, and the game now keeps `rush_score` (this round, zeroed each round) and `rush_best` (what the
  board ranks) — so the board means what the game says it means.
- The game's rule is now **tested headlessly with fake capabilities** (`tests/games/CoinRushRound.spec.luau`):
  a pickup scores for the round, a round end records the best and starts the arena over, a weaker round does
  not lower the best, and a late joiner starts at zero. The rule takes its player list by injection for
  exactly that reason.
- `scripts/verify.sh` now **discovers** the pure trees under `capabilities/*/shared` instead of listing them,
  so a capability added tomorrow is analysed without anyone editing the gate.
- `coin-rush` places its pickups with `Collectables.Mode = "World"` on the arena's real platforms (its disc
  mode had floating orbs over the gaps), its arena numbers no longer overlap the central disc, and its funnel
  no longer mislabels a purchase as a round end.

## Plan 13 — execution notes

What changed beyond the plan:

- `Capability.destroy(parts, context, apis)` was added to the kernel: `Destroy` had been in the contract since
  Plan 3 and **nothing called it**. It now runs last-first, isolated per capability, and is covered by a test —
  so the other half of the lifecycle is real rather than a convention.
- The orb animation moved from every `Heartbeat` to a **bounded rate** (`AnimationSeconds`, default 0.1 s) and
  only touches the orbs within `AnimationRadius` of a player, so a large world costs what the player's
  surroundings cost. The bob phase now comes from the caller, so a rebuilt chunk animates identically.
- The seeds are config (`Worldgen.Seed`, `Collectables.Seed`), with the old constant as the default, and
  `WorldgenLayout.spec.luau` pins the contract that a different seed means a different world.

**Toolchain: not installed, and it could not be.** `rokit.toml` pins rojo, wally, selene, stylua and
`luau-lsp`, but Homebrew has **neither `rokit` nor `luau-lsp`** (`brew install rokit` suggests `rocket`/`rotki`;
`luau-lsp` has no formula), and the pinned toolchain would need Rokit's own installer — which writes into the
home directory and may edit a shell profile, so the agent did not run it. Consequence: the gate keeps running
with the Homebrew `stylua`/`selene` and the Aftman `rojo`, and **`luau-lsp` stays a skipped check** — the one
that would type-check the realm halves the analyser cannot see. Also noted: **`wally.toml` declares no
dependencies**, so `wally install` has nothing to do. The honest state is recorded here rather than pretended.

**Release: cut.** `wally.toml` 0.1.0 → **1.0.0** (major: the framework broke away from the scaffold it started
as, and the legacy `src/{shared,server,client}` are gone), the changelog dated, tagged `v1.0.0`, pushed, and a
GitHub release published. To do it, `release.mjs` learned to treat **`wally.toml` as a repo's version file**
(it only knew gradle/pom/npm/WordPress); that change lives in the opencode config repo.

The final fresh-context review found **0 Critical and 4 Important**, all fixed in one commit
(`fix(lifecycle): destroy in boot order, stop what was started, and be honest about it`):

- **Review Focus #5 was not delivered and the notes said it was**: `luau-lsp` is not installed and never ran.
  It is stated above as the real state, and the plan's claim is corrected rather than kept.
- `Capability.destroy` was **dead API**: nothing in production called it, so the loops never stopped at
  runtime. The realm runners now return a `destroy()` (so a host — a test harness, a future hot plan — can
  call it), and the function now uses the **boot** order it documented instead of the manifest's order, which
  had `Worldgen` being torn down before the `Collectables` that lives in it.
- `Collectables` discarded its `Worldgen` subscriptions, so a `built` after a teardown would re-populate the
  pickups it had just removed; it now keeps them, disconnects them, and refuses to spawn once stopped.
  `Worldgen` tells its followers a chunk is going before it destroys it.
- `.gitignore` gained `.rokit/` (the plan's own step, which was skipped when the toolchain turned out not to
  be installable) and the changelog records this pass under 1.0.0.

## Plan 12 — execution notes

Deviations from the written plan (each with its reason):

- The hooks are resolved in **`Start`**, not `Init` (see the Critical below); the plan's server step said
  `Init`, which would have resolved them against capabilities that do not exist yet.
- Every SFX is **bounded** (`Debris`): a sound whose asset never loads never fires `Ended`, so relying on
  `Ended` alone would leak one `Sound` per event.
- The client has a **`Destroy`** and the ambient fades in with `Mix.fade`, which also gives that tested
  function its use.

The final fresh-context review found **1 Critical and 5 Important**, all fixed in one commit
(`fix(audio): resolve the hooks after every Init and bound every sound`):

- **Critical:** `Audio` read its hooks in `Init`, but it is ordered **before** `Collectables`/`Shop`, so
  every lookup was nil and **every SFX hook was dead on arrival** — the same boot-order bug Plan 10 fixed for
  `Analytics`, and invisible to the gate for the same reason (pure tests cannot see a boot order). Resolving
  the hooks in `Start` fixes it.
- A hook landing on a non-signal field threw and took the whole capability (ambient included) down; the
  dynamic index is now validated as a signal. A wrong-but-well-formed `SoundId` leaked a `Sound` per event;
  every SFX is now bounded. The server created its remote folder _after_ work that can throw, and the client
  waited for it **for ever** (`platform/client/Remotes.lua` had no timeout, unlike the Runner's waits): the
  folder is created first and the client's wait is now bounded. The client was not idempotent, and the guide
  claimed the id check catches a typo when it only checks the shape.

## Plan 11 — execution notes

Deviations from the written plan (each with its reason):

- `scripts/new-game.sh` gained **`--refresh <Name>`**: it regenerates a game's Rojo project from the
  capabilities its own manifest already declares, so adding a capability is a manifest edit plus one
  command instead of hand-written JSON. Without it, the plan's own Task 3 had no way to map the new
  capabilities (see the Critical below).
- `DailyRewards` claims **on join** by default (`AutoClaim = true`), so the reward is real without a UI
  nobody built; a game with its own claim calendar sets it to `false`.
- `Leaderboard` caches the page (15 s) and publishes only when a score actually changed, so a HUD
  refreshing it does not spend the store's quota.

The final fresh-context review found **1 Critical and 4 Important**, all fixed in one commit
(`fix(leaderboard): derive the project from the manifest, and never claim a place beyond the page`):

- **Critical:** the Rojo project mapped **neither** new capability, so `Capability.assemble` threw and the
  place **could not boot** — and `tests/scripts/place-structure.spec.mjs` checked a **hardcoded** capability
  list, so it passed while the game was broken. The check now derives the list from the game's manifest (the
  same source the generator refreshes from), which is the check that would have caught it.
- `Board.place` gave a precise place to a player outside the page we hold (always "101st") and disagreed
  with `Board.top` about ties; `top` now carries the shared `Place` and `place` returns nil beyond the page.
- `place` read a full page per call and `publish` wrote every player every interval with its errors
  swallowed; both are fixed.

Deferred: the board has **no UI yet** (it is an API awaiting a client part), and the daily claim has no
"claim" button either — it simply happens on join.

## Plan 10 — execution notes

Deviations from the written plan (each with its reason):

- `Analytics` subscribes in **`Start`**, not `Init`; the plan's server step said `Init`, which would have found
  nothing (see the Critical below).
- `Economy.changed` fires the **applied** delta, not the requested one, so a listener sees what a multiplier
  actually did.
- `Monetization` clears a player's pass cache when a purchase finishes, so a pass bought mid-session counts
  at once.

The final fresh-context review found **1 Critical and 3 Important**, all fixed in one commit
(`fix(analytics): subscribe in Start and report what actually happened`):

- **Critical:** `Analytics` looked its collaborators up in `Init`, but it is ordered **before** them
  (`Depends = {}`, `Priority = 0`), so every lookup returned `nil` and only the `join` step was ever
  reported — the feature was dead on arrival while the gate stayed green (pure tests cannot see a boot
  order). Subscribing in `Start` (after every `Init`) fixes it.
- A pass bought during a session kept reading as unowned, because the ownership cache stored the refusal and
  nothing refreshed it; the guide claimed a missing `AssetId` meant "no catalogue entry" when it is actually
  refused; and the economy amount reported to analytics disagreed with the balance whenever a multiplier
  applied.

## Plan 9 — execution notes

Deviations from the written plan (each with its reason):

- `Worldgen` publishes an **idempotent `live()`**, not only the `built`/`removed` signals: a listener that
  arrives after the world exists must be able to catch up instead of depending on boot order. `key` is
  exposed in **both** modes (the bounded one lacked it, which would have crashed the default `World` mode).
- `Collectables` does **not** declare `Worldgen` in `Depends`: `Disc` mode needs no world, and a game without
  `Worldgen` must still boot. `World` mode looks it up lazily and refuses with a clear message, and `Worldgen`
  now carries `Priority = -10` so it initialises first anyway.

The final fresh-context review found **1 Critical and 3 Important**, all fixed in one commit
(`fix(world): publish what is already built and stop hard-depending on the world`):

- **Critical:** the bounded area — and the endless spawn chunk — was published **inside `Worldgen.Init`**,
  before `Collectables` subscribed, so a bounded game in the default `World` mode got a silently empty map,
  and a joining player saw orbs in the distance but none underfoot. The `live()` catch-up fixes both,
  independent of boot order.
- `Collectables` hard-depending on `Worldgen` killed the boot of a data-only game (the Plan 5 Critical,
  reintroduced) while the gate stayed green; the lazy lookup turns it back into a reported, isolated skip.
- `built` fired inside the `pcall`d build, so a subscriber that threw would leave the folder untracked and
  the sweep would retry that chunk for ever; it now fires only once the build is safely tracked.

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

## Plan 4 — execution notes

Deviations from the written plan (each with its reason):

- The plan was **rewritten mid-way**: the user required worlds to be **procedural so the game is endless**,
  so it now covers both modes (infinite chunks + bounded area) and spec §5.5 was updated to match.
  `Collectables` left this plan for Plan 5.
- A pure module cannot `require` another (Roblox resolves by instance path, the headless CLI by relative
  path), so `Layout` takes its shared helpers **by injection** (`Layout.Helpers`); the realm parts and the
  tests build them. This is a Global Constraint of the plan and of the framework.
- The first draft of the chunk manager used a parenthesised Luau if-expression, which does not parse;
  replaced with a plain helper.
- **Process failure, recorded honestly:** a `stylua . && … ; git commit` chain committed a file that did
  not parse, because the commands after `;` ran regardless and the `VERIFY OK` I read came from a stale
  log. Fixed in a follow-up commit; from then on the gate's exit code is checked before any commit.

The final fresh-context review found **1 Critical and 6 Important**, all fixed in one commit
(`fix(world): guarantee the spawn chunk and scope the spec invariants`):

- **Critical:** the spawn guarantee only existed in the pure layout — `Init` built no chunk and the sweep
  only ran for players that already had a character, so a joining player fell into the void. `Init` now
  builds the origin chunk before any player exists, and `Chunks.around` returns the centre chunk first.
- The bounded-only map-radius invariant was applied to infinite specs (any platform wider than 70 studs
  killed the streaming loop silently); a platform wider than half a chunk escaped its own chunk; the server
  re-derived unvalidated numbers instead of one resolved source (`Layout.settings` is now exported and is
  the only source); `Environment` stacked duplicate Lighting effects and could animate an `Atmosphere` it
  did not own (it now reuses what is there); the spec's `Ambient`/`ClockTime` were validated but never
  applied (ambient now lerps with the cycle); and the per-capability config key convention was undocumented
  (now in the guide and spec §7).

## Plan 5 — execution notes

Deviations from the written plan (each with its reason):

- **Zero cost** became a hard rule (spec §10) before this plan was executed: only free Roblox services and
  free tooling. Audio is the one asset type that costs Robux to upload, so the framework takes audio from
  the free catalog; DevEx eligibility is a platform condition, not a framework expense.
- The kernel learned that **a capability whose dependency failed must be skipped too** — otherwise
  `Economy` would run against a `nil` `Persistence` and fail at runtime instead of being reported.
- `until` is a **reserved word in Luau**, so the session lock field is called `expires`.

The final fresh-context review found **3 Critical and 4 Important**, all fixed in one commit
(`fix(data): separate the counter namespace, never save an unloaded profile, and lock sessions`):

- **Critical:** `Progress` used the counter `"orbs"`, which the schema treated as a reserved profile field,
  so the orb total never accumulated and milestone 1 fired on every pickup — counters and the balance now
  live in separate namespaces (`withCounter` refuses the balance's name); a write before the async load
  resolved could **wipe** a real save — `get` now waits (bounded) for the load and `save` refuses to persist
  a profile that was never loaded; and `Collectables` required `Worldgen`, which a game composing only the
  data capabilities does not map, so the whole server boot died — the cross-capability require is gone and
  `Plan.Helpers` no longer carries an unused key helper.
- **Important:** `Reward` reached into `Persistence`'s schema instead of its API (now `hasReward` on the
  public API); writes were last-write-wins (now `UpdateAsync` with a **session lock**, released on leave);
  and the pickup rule had no test (it is now the pure `Collectables/shared/Claim.lua`, covered by
  `tests/capabilities/CollectablesClaim.spec.luau`).

## Plan 6 — execution notes

Deviations from the written plan (each with its reason):

- `Shop/shared/Checkout.lua` was added so the purchase decision is **pure and tested**: the plan only had
  the pure catalogue, which left Review Focus #2 (unaffordable / maxed) with no test. It takes the pricing
  function by injection, because a pure module cannot require another.
- `Monetization` grants and records in memory and persists **once**, undoing the in-memory grant when the
  write fails — the plan's original two-save order could confirm a receipt without paying it.
- `Analytics.logEconomy` ignores an unknown flow instead of throwing, matching its own "it never throws".

The final fresh-context review found **1 Critical and 4 Important**, all fixed in one commit:

- **Critical:** the receipt was persisted before the coins in **two separate saves**, so a paid purchase could
  be silently lost (the retry saw the recorded receipt, confirmed, and paid nothing). One write now covers
  both, and a failed write is undone via `Persistence.restore` so Roblox's retry can pay it.
- **Important:** `Analytics` threw into gameplay on an unknown flow (and its signature disagreed with the
  plan); the shop purchase path had no test (now the pure `Checkout`, which also gave the refusal reasons
  their own assertions); `Catalog.normalise` silently kept the last of two entries sharing an id; and a
  `Growth` below 1 could make each level cheaper and round a price down to zero.

Process note: the Shop test file was swept into the plan's own commit (`git add -A`) instead of the feature
commit, so the ledger's "task 1 tests" line points at a file that landed one commit earlier.

## Plan 7 — execution notes

Deviations from the written plan (each with its reason):

- **Task 2 ran before Task 1.** The generator validates that every capability a game declares already
  exists, and `Hud` is created in Task 2 — so generating first would have been refused. `Hud` came first,
  then the game.
- The `Hud` client connects its event in `Init` (the plan's `Start` sketch re-required the module, which
  the plan's own note said not to copy); Selene then caught the leftover unused `ReplicatedStorage`.
- The plan's `Stats.changed` test assumed a newly added stat is not a change; it is one, even at zero, and
  the assertion now says so.
- Orb Rush uses `Worldgen.Mode = "Bounded"` (its original island ring, and what `Collectables` supports:
  it lays its items out in a disc). `Mode = "Infinite"` is one config line away once collectables can
  stream with the chunks.

**Deleted, and recoverable:** `src/shared`, `src/server`, `src/client` and `tests/Util.spec.luau`. Their
last commit is `9236d1d` (the game composition commit) and the whole history is on `main`, so any file can
be restored with `git checkout <sha> -- src/server/OrbService.lua`. The deletion happened only after the
replacement built (`rojo build projects/orb-rush.project.json`) and `./scripts/verify.sh` passed, and the
deletion commit is separate from the composition commit so it can be reverted on its own.

The final fresh-context review found **0 Critical and 3 Important**, all fixed in one commit
(`fix(hud): refresh the counters that changed and stop leaking subscriptions`):

- `Hud` opened one `Economy.changed` subscription per player inside the `loaded` handler and never closed
  it: every player who ever joined left a live handler on a shared signal. Each player's connections are
  now tracked and disconnected on leave.
- The `orbs` row lagged by one: `Hud` only listened to `Progress.crossed` (milestone-only) while
  `Collectables` spends before it counts, so the push read the pre-increment value. `Progress` now emits a
  `changed` signal after every counter write, and `Hud` follows it — a counter no longer only refreshes when
  it crosses a milestone.
- `README.md` still advertised `luau tests/Util.spec.luau`, a file this plan deleted; it now points at
  `tests/core/Util.spec.luau` (and that spec gained the exact-thousand case the deleted one had).

## Plan 8 — execution notes

Deviations from the written plan (each with its reason):

- `icon()` accepts **only** 512×512 (the size Roblox takes for a game icon), so the pixel-level tests use
  `thumbnail()` for small sizes.
- `0` in the publish config means "not set yet": a dry run accepts it (the guide's template ships it) and a
  real run refuses it.
- The plan's asset-upload step was **removed**: the icon and thumbnail endpoints take the image file itself,
  so uploading a reusable asset and polling its operation would have been dead code. The guide says so, and
  names the endpoint each request goes to.
- `scripts/publish.mjs` reads the same `projects/<slug>.publish.json` the storefront does (the environment can
  override the ids), because the guide tells the human to put them there in one place.
- The gate's Node step **fails** when `node` is missing and `.spec.mjs` files exist: the new tooling is
  Node-only, so skipping would silently drop all of its coverage (format and lint tools stay skippable).

The final fresh-context review found **1 Critical and 5 Important**, all fixed in one commit
(`fix(publish): point the thumbnail at its endpoint and read the ids from the game`):

- **Critical:** the thumbnail request was missing its `/image` suffix, so it posted the picture to the
  sibling alt-text path. The test only matched `/game-thumbnails/`, which is why it passed while broken; it
  now asserts the whole path.
- The upload-then-attach flow was incomplete (an unused builder, no poll); `publish.mjs` ignored the ids file
  the guide creates, so following the guide produced "missing ids"; the guide's `"universeId": 0` template
  made the dry run throw; and the gate could silently drop every Node spec.
