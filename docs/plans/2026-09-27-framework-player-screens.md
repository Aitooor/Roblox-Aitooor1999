# Roblox GameFramework — The Screens the Player Touches (Plan 16)

## The problem, measured

`Shop`, `DailyRewards` and `Leaderboard` have a `server/` part and a `shared/` part and **no `client/`
part at all**:

```
=== Shop: server shared
=== DailyRewards: server shared
=== Leaderboard: server shared
```

So the game's economy is **unreachable from inside the game**. A player collects coins and cannot spend
them, cannot claim the streak, and cannot see the ranking. Every one of those systems was verified by
tests and by the boot-order lint, and none of them is visible to a player. This plan is the missing half.

## The shape of the solution

One new client capability, `Ui`, owns the look of the game, and the three capabilities that already own
their data expose it to the client:

- `capabilities/Ui` (client-only): the shared theme, the widget builders, and the one screen that holds
  every tab. Pure specs, so the look is testable without a viewport.
- `Shop`, `DailyRewards` and `Leaderboard` each gain a **remote definition** and a client part that
  renders *their* screen. The server stays the only place that decides anything: the button asks, the
  server answers, the panel shows what came back.

## Global Constraints

- **Server authority, still.** `Ui` never decides a purchase, a claim or a rank. `Shop.purchase` already
  validates affordability and the server order (take the coins, then record the level); the remote only
  carries the request. A client that lies about a price buys nothing.
- **The framework knows no game.** `Ui` may not name a colour of a concrete game's world in its defaults;
  a game tunes the theme through `Config.Ui`, and the defaults must look deliberate on their own.
- **One screen, three tabs.** The three systems share the menu shell, the button and the row. Three
  bespoke screens with three copies of the styling is exactly the duplication this framework exists to
  avoid.
- **Build once, then update properties.** No rebuilding the UI per frame or per state push; the rows are
  created once and their text/colour/enabled state is updated.
- **Scales and navigates.** `UDim2.fromScale` + `UIAspectRatioConstraint`, safe area respected, and every
  control `Selectable` so a gamepad can reach it (rules/11 §2).
- **Pure first.** `Theme` and `Menu` are pure modules with tests: colours, spacing and spec validation are
  facts a test can state.

## Review Focus

1. Can a client buy something it cannot afford, or buy the same level twice, by lying in the remote
   payload? (It must not: `purchase` re-reads the level and the balance on the server.)
2. Does any part of the UI render a number the server did not send? A stale or optimistic balance is a
   lie the player will act on.
3. Does the client rebuild instances on every state push? A purchase must update rows, not recreate them.
4. Is the menu usable with touch, mouse and gamepad, and does it respect the safe area?
5. Does `Ui` know anything about a concrete game?

## File Structure

```
src/framework/capabilities/Ui/
    shared/Theme.lua        pure: the palette, spacing and text sizes
    shared/Menu.lua         pure: the menu/tab/row spec and its validation
    shared/init.lua         the descriptor (Id, Priority; no server part)
    client/init.lua         builds the screen from the spec, once, and updates it
src/framework/capabilities/{Shop,DailyRewards,Leaderboard}/
    server/init.lua         + a remote definition, + the state push, + the request handler
    client/init.lua         NEW: renders that capability's tab from the pushed state
tests/capabilities/UiTheme.spec.luau
tests/capabilities/UiMenu.spec.luau
```

## Task 1: `capabilities/Ui` — the look, and the shell

`UiTheme` (pure) normalises: `Background`, `Surface`, `Accent`, `Text`, `Muted`, `Danger` (each a
`{ r, g, b }` triple), `Spacing`, `Padding`, `Corner`, `RowHeight`, `TextSize`, plus a `Title`. Values are
validated the way `Panel.lua` validates its rows, and a game's `Config.Ui` overrides them.

`UiMenu` (pure) normalises a menu spec: `{ Tabs = { { Id, Label, Rows = { { Id, Label, Value, Cost,
Enabled, Action } } } } }`, with unique ids and a `Action` from a known set (`"buy"`, `"claim"`, `"none"`),
so the renderer never has to guess what a row does.

`Ui/client` builds the `ScreenGui` once: a toggle button (always visible), a panel with a tab strip and a
scrolling row list, a `UIAspectRatioConstraint`, `UIPadding` for the safe area, and rows that are created
once per tab and then updated (`Label`, `Value`, `Cost`, `Enabled`) by a `render(spec)` call. Opening and
closing tween the panel; every button is `Selectable` and the first is `GuiService.SelectedObject`.

## Task 2: `Shop` reaches the client

`Shop/server` gains `DEFINITION = { Folder = "Shop", Events = { "State" }, Functions = { "Buy" } }`:

- on join, and after every purchase (and on `Economy.changed`), it pushes `{ offers, levels, coins }` for
  that player — the client is told, never asked;
- `Buy.OnServerInvoke(player, id)` calls the existing `purchase` and returns its verdict, so a refusal
  reaches the player as a toast instead of silence.

`Shop/client` depends on `Ui` and `Feedback`, keeps the pushed state, and renders the Upgrades tab: one
row per offer, with its next level's cost, disabled when the player cannot afford it.

## Task 3: `DailyRewards` and `Leaderboard` reach the client

The same pattern, their own remotes and their own tabs: the streak (with the reward for today and whether
it is claimable) and the ranking (the top entries, with the player's own position highlighted).

## Task 4: The games declare the look

`Config.Ui` in the three manifests, so each game's screens match its world (the same colours the icons
use). **`Ui` must also be listed in each manifest's `Capabilities`**: the generated Rojo project maps
`shared/` and `client/` **per declared capability**, so a capability that is only pulled in by a
`Depends` would not be in the place at all and the require would fail at runtime. This was a mistake in
the first draft of this plan (it claimed no declaration was needed), and the fix is the explicit one:
the manifest says everything the place contains.

## Task 5: Docs, changelog and the plan index

`docs/guides/how-to-create-a-game.md` gains the "what the player sees" section, the changelog gets its
bullets, and this file is added to `docs/plans/README.md`.

## Verification

- `./scripts/verify.sh` green, including the boot-order lint (a new `client` part with a `Depends` must
  satisfy the same `deferred:` rules as every other realm part).
- Pure tests for the theme and the menu spec.
- The structural check must still find every capability's parts mapped per realm.
- Manual: the three tabs open, a purchase updates the row and the balance, and nothing is rebuilt.

## Self-Review

- The client never computes a price, a balance or a rank: it renders what the server pushed.
- One shell, one theme, three tabs — no styling is written twice.
- The only thing that is new and risky is the *look*, which is why the look is pure and tested.

## Deferred (not this plan)

- A visible shop row that spends Robux (`Monetization` has the passes; the store screen is a dashboard
  step).
- Console-specific navigation polish beyond `Selectable`.
- Localised strings (every label is English for now).
- **A click sound.** The renderer would have to name a hook, and the games' `Audio` config is empty
  (`Audio = {}`), so the hook name would be invented. It goes in when the free-catalogue ids do.

## Execution notes

Task 1 is done and in: `capabilities/Ui` (pure `Theme`, pure `Menu`, one client renderer), with
`UiTheme`/`UiMenu` specs and the three manifests declaring it. Two things the first draft got wrong,
found by writing the thing:

- **A shared palette was a real bug, not a hypothetical.** `Theme.normalise` started with
  `table.clone(DEFAULTS)`, which is a *shallow* clone: the channel tables were shared, so a game's
  screen could write into another's colours. The spec caught it; `clone` now copies every group.
- **`Ui` has to be declared** (see Task 4). The generator and the structural checks take the
  capabilities from the manifest, so "pulled in by a dependency" would have built a place with no `Ui`
  in it — a require failure at runtime, invisible to every test that existed. The manifests now list it
  and the projects were refreshed.

### Task 3 (done): the ranking and the streak

`Leaderboard` pushes its board (the top rows, names resolved once each and cached, and the player's own
place only when they are off the page — a wrong place is worse than none, which is why `place` answers
`nil` outside the page we hold). `DailyRewards` gets a claim button, and the games set `AutoClaim = false`:
the framework already said that a reward that needs a button nobody built is a reward nobody gets, and the
reverse now holds — with a button, arriving silently on join is the wrong behaviour.

All three tabs are in: **UPGRADES**, **DAILY**, **RANKING**, one shell, one theme, no styling written twice.

### Task 2 (done): the Shop reaches the screen

`Shop` now has `DEFINITION = { Folder = "Shop", Events = { "State" }, Functions = { "Buy" } }`, pushes a
snapshot (every offer with its level, its next cost, and the balance) on profile load, on every purchase
and whenever the balance moves, and answers `Buy` with the verdict from the same `purchase` the server
already had. The client only decides what a row *looks like*: a button is live when the pushed balance
covers the pushed cost, and the server decides again when it is pressed.

A third thing the first draft got wrong, and the gate caught:

- **The boot-order lint was behind the kernel.** It read `Depends` from the *shared* descriptor only,
  and flagged `client/Shop reads Ui in Init` even though `Shop/client` declares `Depends = { "Ui",
  "Feedback" }` in its own part. The kernel does honour a part's own list (`core/Capability.lua` builds a
  composition per realm part from `part.Depends`), so the lint was wrong, not the code: it now reads the
  part's source as well. The alternative — moving the dependency into the shared descriptor or faking a
  `deferred:` marker — would have encoded a lie to satisfy a blind check.
