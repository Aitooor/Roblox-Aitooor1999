# Ciudad • Puerta Azul

## Current six-player layout

The grid has 52 studs between intersections. The planner retains its conservative 68-stud time budget. Civilian players power the grid while guards protect them. When no civilian is standing a guard can repair in 2.2 s. A shield stuns the pursuer in place. The monster routes around corners but requires a clear last segment and cannot capture inside active light. The next objective leads to one dark generator, then the golden key and exit. Earlier references to seals and selectable roles below are historical.

For regression testing enter Casa 7, wait in the center until its light expires, then test a capture and continuation. In Noche verify a purchased light pistol disappears on escape and stays hidden in Plaza while remaining charges persist.

## Distrito 67

Start from Git and apply only the changed scripts to Pueblo DEV (78512411467281).
The recovery notes below describe an older export. Do not copy it over Team Create.

- District.lua chooses quadrant, entrance, station, shelter and gate templates on
  the server. Keep the 6 × 6 street skeleton and the 382-stud envelope clear.
  Venues.lua adds the four walkable shortcuts, including the moving projector,
  timed market shutter, workshop horn and train. The model exposes Semilla.
- The queue offers engineer, guard and messenger. The server owns skills, seals
  and capture. Finished seals survive a power cut. Activation points are awarded
  once per generator. Roles and round statistics reset on departure.
- The first crossing starts a shared 15-second clock. Escaped players share one
  directional light, one decoy and one rescue. A teammate caught during the
  countdown must still cross. Only those who crossed enter Noche. Solo crosses
  immediately. No new checkout starts once the gate opens.
- Run `luau tests/ciudad/check.lua`, `luau tests/ciudad/district.lua`, Rojo and
  `scripts/verify.sh`. The duration checks estimate unobstructed travel. In DEV
  test two and four clients, simultaneous rescue attempts, a disconnect during
  countdown, and a pending purchase. Check replay and other doors separately.

## Historical recovery notes

This recovery copy adds Ciudad to Aldo's local Ceredy v6 export. The exact original
XML SHA-256 is e4480080b48ca3dc75c0bb68ff433faf5f9de86129a19174a79da8c4cc4d1801.
Use studio-backups/Pueblo.rbxlx to test the complete map in Studio. Keep this
private test copy separate from the published place. The Rojo source project
alone does not include the Pueblo scenery. To reproduce the combined XML from
the exact original, run `python -I tests/ciudad/assemble.py INPUT.rbxlx NEW.rbxlx`.
The adapter refuses a different input hash or an existing output.

## Pánico 67 & current v29 mechanics

Enter the blue gate at Casa 7. Choose difficulty (`Fácil` `4:00`, `Normal` `3:30`, `Difícil` `3:00`)
and a distinct role before the countdown ends:

- **Ingeniería:** `1.1s` repair speed (vs `2.2s`), `+25s` extra duration on powered lights, and
  `[F] ⚡ Reforzar` (`18s` cooldown — adds `+18s` to the lowest active generator or grants instant next repair, `+150` pts).
- **Guardia:** `1×` auto-shield (saves from 1 hit with `🛡️ ¡ESCUDO ACTIVADO! +300` pts, `2s` immunity and
  teleports El Vigía away), and `[F] 📣 Atraer` (`20s` cooldown — lures El Vigía for `4s`, `+120` pts).
- **Mensajero:** `25.5` base `WalkSpeed`, every 3 toasts or 1 golden toast charges `🔋 Batería` (instant
  generator power `+12s`/`+250` pts, or `+50%` instant seal progress/`+150` pts in Phase 2), and
  `[F] 🧭 Ver luz` (`18s` cooldown — marks nearest unpowered generator for `8s`, `+80` pts).

Skill buttons remain visible as a disabled cooldown pill (`⏳ Xs`) while recharging and accept `[F]`
(keyboard) or `Y` (gamepad).

### Gameplay, tension & HUD

- **Lethal Vigía collision:** Turbo (`Q` / gamepad `X`) and `SIX SEVEN` overdrive are for escaping,
  **not** stunning El Vigía. Colliding with El Vigía outside safe zones catches the player immediately
  (except Guardia's `1×` auto-shield). El Vigía no longer self-stuns on walls during bursts.
- **Recurring waves (~every 45s in Phases 1–2):** `Tranvía Fantasma` (moving safe zone),
  `¡Lluvia de Panes ×2!` (spawns a Golden Toast 67 + double toast points), and
  `¡Apagón Relámpago ×2!` (faster Vigía + double generator points).
- **Dopamine & orientation:** near-miss bonus (`⚡ ¡POR LOS PELOS! +150` pts), glowing `PAN 0/7` →
  `SIX SEVEN` streak bar, Phase 2 `FaroSello` neon column + `🎯 SELLO 1/3` Billboard, Phase 3
  live `🚪 PORTÓN • X m` marker, zero-overlap exit overlay (keeps `EnEstePueblo` hidden during the
  `1.5s`/`4.5s` result card), and transition to Phase 2 Pueblo `Noche` with El Vigía.
- **Dynamic menu (`Interface.lua` + `Idiomas.lua`):** rotating multi-door title screen
  (`01 La Puerta Roja`, `02 Juegos de Ceredy`, `03 Ciudad • Apagón`) and tabbed `CÓMO JUGAR`
  guide (`GENERAL`, `01 ROJA`, `02 CEREDY`, `03 CIUDAD`) in `ES`, `EN` and `PT`.

Captures use the shared Suspenso screen, Tienda inventory and existing Continuacion product.
The ReceiptLedger SecondChance module validates the offer identity and deadline.
A valid return restores the player to the center with five seconds of protection.
Studio only simulates the transaction. Never publish backup refs directly.
Run `luau tests/ciudad/check.lua` and `luau tests/ciudad/district.lua`. Verify real multiplayer,
controls and receipts in `Pueblo DEV` before promoting changes.

## Pueblo DEV (Aura67 Games)

- Private Team Create experience: universe `10791055759`, place `78512411467281`.
- Official production experience (never overwrite from DEV): universe `10790258069`, place `90894382439911`.
- `Catalogo.lua` keeps `ventas = false` outside the official experience and sets `simulacion = true` in both Studio and `Pueblo DEV` so Aitor and Aldo can test the full shop/continuation flow from the live Roblox client without real Robux charges.
- `Progreso.lua` and `Tienda.lua` also guard pass ownership checks and `ProcessReceipt` to `game.GameId == 10790258069`.
- Never publish directly from `backup/*` refs or untested `Pueblo DEV` states. Verify privacy, sound asset access and multiplayer in `Pueblo DEV` before promoting changes to the official place.
