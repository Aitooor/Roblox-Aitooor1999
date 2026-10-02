# Roblox GameFramework — The First Five Minutes (Plan 17)

## The problem, seen from the player's chair

The three games boot, generate a world, pay coins and open a menu — and they look and read like nothing
on the platform. A study of what works (see the memory note "What real Roblox games do that ours
don't") says the gap is four things, in this order: the UI speaks text where the platform speaks icons,
the first half minute teaches nothing, the maps have no gates, and the storefront copy sells nothing.

Techniques only, never content: no names, texts, emojis, pets or systems from other games, and no
Toolbox assets. The project's reference rules (`rules/13`) apply to every task below.

## Global Constraints

- **Server authority, still.** A prettier button buys nothing by itself; every price, claim and rank is
  still decided on the server.
- **No new systems before the look works.** This plan changes presentation and content (theme, layout,
  copy), not the framework. If a task needs a new capability, it does not belong to this plan.
- **One game proves it first.** Everything below lands in `coin-rush` first, because it is the only public
  game with traffic: the player in the screenshot is the specification. The other two follow by copying
  the proven values, never by inventing their own.
- **Measured, not eyeballed.** Each task states how it is checked in a real join (what the player sees
  in the first 30 seconds, what the first upgrade costs in orbs, what the storefront page says).

## Review Focus

1. Does anything here copy content instead of technique (a name, a text, a layout, an asset)?
2. Can a player who reads nothing still play (icons, colours, placement)?
3. Is the first reward immediate and the first upgrade inside a minute of play?
4. Does the storefront page read like the genre's own (one mechanic per line)?

## Task 1: The button bar (icons, not text)

`Ui` gains an icon strip: big round buttons with a colour and a glyph each (Shop, Daily, Ranking, Help,
close), built from the pure theme like everything else. The text tabs stay underneath as the labels the
buttons open — the menu stops demanding reading to be navigated.

Checked by: a join where the bar is visible without opening anything, and every button opens its tab.

## Task 2: The first thirty seconds

- The spawn disc grows pickups first: a new player collects within seconds, without walking anywhere.
- The first upgrade of each game costs what ~60 seconds of collecting pays (today it costs 150 with
  orbs worth 1). The numbers come from the manifests, not the framework.
- The landing message stays two lines: what to do, and where the menu is.

Checked by: a fresh join collecting in under 10 seconds and affording an upgrade in under a minute.

## Task 3: Gates, not discs

Each bounded map gets a second zone behind a visible gate (a threshold the HUD already tracks), with a
landmark the player can see from the spawn. The unbounded game gets its next chunk band as the gate:
further out, better orbs.

Checked by: a screenshot from the spawn showing the gate, and a join reaching past it.

## Task 4: Storefront copy in the genre's language

One mechanic per line, in the voice the platform rewards — written fresh, in English, without borrowing
any game's words:

- what you do in one line,
- what grows in one line,
- what the loop pays in one line.

Checked by: the three game pages reading like their genre, and nothing in them traceable to another game.

## Verification

- `./scripts/verify.sh` green, and the three games republished.
- A real join per game confirming the task's check (the record in `FrameworkDiag_v1` proves the boot;
  eyes prove the rest — this plan is the one place where screenshots are the test).
- Nothing here may break the boot report: `boot_last` keeps listing every capability that came up.

## Self-Review

- Technique, never content: every borrowed idea names the game it was learned from in the plan notes.
- The framework did not grow: `Ui` learned icons, the manifests learned numbers, the pages learned copy.
- The next plan after this one is content per game (a landmark each), not more framework.

## Deferred (not this plan)

- Pets, eggs, codes, trading: systems, not presentation.
- Sound design beyond the existing hooks.
- Any new capability or any change to the boot order.
