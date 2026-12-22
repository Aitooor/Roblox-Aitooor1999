# Permanent Architecture, Reuse & Design Standard (`Aitooor1999`)

> **Scope:** Mandatory for every experience built under **`Aitooor1999`** on the **Roblox GameFramework** inside `E:\Aitor\Roblox-Aitooor1999`.

## 1. Goals
1. **Unify and abstract** all common UI, UX, and gameplay systems — both in **Spawn/Plaza** and **In-Game** — as reusable capabilities under `src/framework/`.
2. **Total visual coherence:** Every screen, prompt, modal, porch, and HUD feels like one cohesive game, never disconnected minigames.
3. **Clean, short, modular code:** Apply **SOLID**, keep every `.lua` / `.luau` / `.mjs` file **`<= 100` lines**, strictly typed (`--!strict`), and easy for any AI or human to extend.

## 2. Why
- **Zero duplicated work:** Build each shared block once and reuse it across every mode and future game.
- **+12 visual quality & retention:** Fast, readable, visual UI across PC, Console, and Mobile increases engagement and monetization.
- **Predictable scalability:** Small modules and pure headless specs let you ship new modes or games without regressions.

## 3. Visual & Reuse Rules
> **Golden rule:** *Same skeleton, different accent. Reuse and extend; never duplicate.*

- **Official modal/menu reference (`ThemeDefaults.ARCADE_PURPLE`):**
  - Gradient `#45277a` → `#111331`, border `#bc88ff`, rounded corners (`14`), red close button, tabs with glowing bottom bar, `GothamBlack` / `GothamBold` typography.
- **Official waiting-porch reference:** parameterized porch/queue pattern (`Lobby` capability: accent, wait timer, countdown, `READY` button, leave-to-cancel, optional mode slot).
- **Mode-specific customization:** extend shared components via options/accent/callbacks — never build a parallel modal, toast, porch, or HUD from scratch.

### Components to Reuse (Plaza + In-Game)
The Simulator palette and responsive UI components are documented in
[Simulator UI](guides/simulator-ui.md).
**A. Global / Plaza / Framework:**
1. Modals & tabs (`Ui`): same shell, header, `LB`/`RB` tab switching, close via `×`, `Esc`, `ButtonB`, or backdrop click.
2. Toasts & alerts (`Feedback`): single global queue so notices never overlap.
3. Waiting porches (`Lobby`): reusable parameterized queue zone.
4. 3D signs & prompts (`BillboardGui` / `ProximityPrompt`): shared typography, colors, and readability.
5. Global Audio bus (`Audio`): unified UI SFX and per-mode music with fade respecting mute state.
6. Single reward pipeline (`Economy` + `Progress` + `Reward`): coins, XP, wins, streaks, and spins centralized.

**B. In-Game:**
1. Compact top match bar (`MatchPhases` / `Hud`): objective + timer + phase/round.
2. Action / ability / cooldown pills (`Abilities` / `CustomHudKit`): adaptive across PC, Console, and Mobile.
3. Live danger / event banners (`Feedback`): consistent tension language.
4. In-game voting (`RoomVote`): live timer and vote counts.
5. Unified 3D objective markers (`icon • Xm` + `Highlight`).
6. Spectator bar & End-of-Match summary screen (`Victory / Defeat`, rewards, `REPLAY` / `RETURN TO PLAZA`).

## 4. Architecture, SOLID & Code Quality Rules
1. **`<= 100` lines per file** across `src/framework/` and `mcp/` (enforced by Guard 7 & Guard 8 in `tests/scripts/api-contract.spec.mjs`).
2. **SOLID principles:**
   - **S:** one clear responsibility per file (`init.lua` only composes/wires).
   - **O:** extend via config/options/callbacks instead of copy-pasting.
   - **D:** pass explicit dependencies (`ctx.get(...)` only in `Start`, never in `Init`).
   - Keep pure logic in `shared/` with headless unit specs under `tests/`.
   - Place anything reusable across games in `src/framework/`.
3. **Server authority & `--!strict`:** validate every remote argument on the server; `stylua` clean and `selene` with `0 errors / 0 warnings`.

## 5. Cross-Cutting Requirements (Every UI & Feature)
- **+12 visual-first UX:** short copy, crisp icons, **0 unnecessary scroll**.
- **PC + Console (Gamepad) + Mobile from day 1:**
  - Console: auto-focus (`GuiService.SelectedObject`), close with `B`/`○`, tab switch with `LB`/`RB`, gamepad key glyphs (`RT`/`LT`, `X`/`Y`).
  - Mobile: responsive `Scale` + `UIScale` (`667×375`+), never covering the left thumbstick or right jump button.
- **100% i18n (`Locale`):** every visible string localized with zero tofu glyphs in `Gotham`.
- **SemVer 2.0.0 (`SemVer`):** `MAJOR.MINOR.PATCH[-prerelease][+p<PlaceVersion>]` — never use raw `PlaceVersion` as release version.

## 6. Workflow Going Forward
1. Check existing capabilities in `src/framework/` before building any UI or system.
2. When a reusable capability is missing, extract it as a short (`<= 100` lines) SOLID module in `src/framework/` with a pure `shared/` test.
3. Store Studio place files (`.rbxl` / `.rbxlx`) in `projects/` (tracked in Git).
4. **Dual-experience rule (Prod + ` DEV`):** Every new experience under `Aitooor1999` gets two Roblox experiences:
   - **Production:** `<Experience Title>` (`projects/<slug>.publish.json`)
   - **Development:** `<Experience Title> DEV` (`projects/<slug>-dev.publish.json`)
   All iteration, Studio saves, and playtests run on ` DEV` first; only verified builds promote to Production.
