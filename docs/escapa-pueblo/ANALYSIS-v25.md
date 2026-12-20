# Escapa de este pueblo (En este Pueblo) v25 — baseline and migration plan

Baseline for migrating **Escapa de este pueblo** (originally *En este pueblo*, Aura67 Games) into the GameFramework via an isolated clone (`EscapaPuebloTest`) so the original live place (experience `10790258069`, place `90894382439911`) and local v25 `.rbxlx` are never modified.

## Baseline

- Source (kept read-only): `Escapa de este pueblo - Compras seguras.rbxlx` (49,512,428 bytes, SHA-256 `8955fe9aaeefc641518906429b8789c7188427f9db22dcc10c6ebae22fa88720`).
- Cloned Phase 1 test place (local, gitignored): `.local/escapa-pueblo/test-clone/Escapa de este pueblo - Framework Test.rbxlx` (49,549,138 bytes, `+36,710 bytes` for the 19 injected GameFramework modules and folders).
- Original world inventory: `11,991` Part, `1,020` WedgePart, `323` Model, `145` PointLight, `33` SurfaceGui/TextLabel, `14` Sound, `12` ProximityPrompt, `8` Seat, `Lighting.Technology = Voxel` (`1`).

| Script | Class | Lines | SHA256 |
|---|---|---:|---|
| `ReplicatedFirst.Llegada` | LocalScript | 21 | `11b559b48154d696ba72f79e72bed48e4017592161c08bf4108e39871aeaeae8` |
| `ReplicatedStorage.Catalogo` | ModuleScript | 45 | `64e5548871b7358afa406f6a7759ead967ad28d9ed59694d3629d67fc3da8e99` |
| `ReplicatedStorage.Cosecha` | ModuleScript | 79 | `f52d8333ae73e8f577aee7458cd8ad61dbfed943b3ee5f59f72ca61cd29d83bc` |
| `ReplicatedStorage.Ecos` | ModuleScript | 115 | `5a7b38c538438198ab433b1654604e28e7fdde1f9351bb5df545f520d951fdd4` |
| `ReplicatedStorage.FeriaUI` | ModuleScript | 155 | `62b9676537db90313e096233e0da6af05f34aa50fcfba442c6245973521d9238` |
| `ReplicatedStorage.Gesto` | ModuleScript | 300 | `180d3e9f999a0ab9a314aeb5e3b6c4694a4d313fba3c3c7f99857f5a9c11988c` |
| `ReplicatedStorage.Idiomas` | ModuleScript | 251 | `47e32a9fabe1bcee5a1a7d7e105878a868c7ef4f118853fb0c201ab3149daa4c` |
| `ReplicatedStorage.Nevada` | ModuleScript | 44 | `b4f91b98c4d628fb87db11afbef5bc2256a39e0156d4acf60b28af75f087d41d` |
| `ReplicatedStorage.Orientacion` | ModuleScript | 72 | `ffee316f847193eded2b2d4bfd9ff1d9a5dee49b682cb2286b3ebe76dc447de6` |
| `ReplicatedStorage.Panel` | ModuleScript | 237 | `f9de7d487102a696203b817ee33aee61e5d3903d67571f6545a8b0601d45e481` |
| `ReplicatedStorage.Productos` | ModuleScript | 6 | `ecb03fcf23860097c5f115b3233209d60e42968b73f5b622c8aef837cb7191b4` |
| `ReplicatedStorage.Regalos` | ModuleScript | 197 | `604fbe6e298e71b1f00f41020e04b28e120dbc27715505663ad6ad79c30b54fd` |
| `ReplicatedStorage.Ruidos` | ModuleScript | 203 | `8b469a965288e98a4632e741c9c6f92c158b12b9b5b702720f39e85f3ec149f8` |
| `ReplicatedStorage.Sombra` | ModuleScript | 69 | `dcfc86bbb884633b7691a3d8eda6b420fb60f0764a39dbf1b31f2d5fe1f5a67b` |
| `ReplicatedStorage.Suspenso` | ModuleScript | 218 | `e724acf4546159b5db3f42497daeb65ce2d9289f1067c6e4fb8497cc9bcdb2d9` |
| `ServerScriptService.Ronda` | Script | 523 | `85be533aeddf0f29ef5efb4acda3a7bb94ce287070b07c0922b8cb7a653925c3` |
| `ServerStorage.Acecho` | ModuleScript | 179 | `0b90be5bdcfa62e4e0c5dfc179481580ee65e56737c28c9e3e38cd97c21e36fe` |
| `ServerStorage.Arte` | ModuleScript | 109 | `cd81f1f153928789b2d7ab9ce2480b6d7789d9f336841118384fde3ca85694fb` |
| `ServerStorage.Bosque` | ModuleScript | 144 | `0d98d59077cd2e2ef5791201368b419fdda7a373529572c7149aab21b494f760` |
| `ServerStorage.Calles` | ModuleScript | 54 | `e1eb0bad109e21abf59c11853526d938e4de5daa502a5cd626b2336ffd2caf8d` |
| `ServerStorage.Casa` | ModuleScript | 312 | `9776f17baf0033a90bdf8448498368b13836a0418a35437c59feff64418e8533` |
| `ServerStorage.Cava` | ModuleScript | 74 | `db55e21e10a2c585813f1743e97de71169c64d7a34b905457d0995f1c8acafdb` |
| `ServerStorage.Feria` | ModuleScript | 212 | `c693ec496575b37fef3a4a39bb8412ba92db26942b99511bb6acd1de6070d778` |
| `ServerStorage.HistorialDeCambios` | ModuleScript | 217 | `474909cd711424f2fcbb3ce34e3729e445e8fed83492d23c1f580ea5eb48400e` |
| `ServerStorage.Medianoche` | ModuleScript | 245 | `9fdbeb8da4cda943497df0d444e6c1d16ffa292bc7b796bce8b89257f8fec5c8` |
| `ServerStorage.Muebles` | ModuleScript | 179 | `094d008104d343708d4c97b6e51a1d94fec48bdc67c5034636c8201399f270ad` |
| `ServerStorage.Navidad` | ModuleScript | 70 | `2faa827531ca9bb1c37567a6ffadf354586972c19ef69348f9e453787bbf6bb5` |
| `ServerStorage.Perimetro` | ModuleScript | 62 | `58f2ff842f82ea7dd9aca62e55238f91a6f807a657318d0192e791f134b03ae8` |
| `ServerStorage.Plaza` | ModuleScript | 117 | `adffbebc2ba2da53a1185588d89e909500fe83b0bbc8b570755467c2243e29af` |
| `ServerStorage.Progreso` | ModuleScript | 190 | `d727936bdc60e5567193b0a00d7a9b8ec385433138ae305cf0682edbf09dfe3f` |
| `ServerStorage.Pueblo` | ModuleScript | 148 | `5c93b4b984942e704345786c148ed8b2b6dfe300894ba685f8c5c7e6d85bc2f6` |
| `ServerStorage.Refugios` | ModuleScript | 101 | `032dd5db0581036b1c8e0d48b6095f3e5092187a9d0cdbee00fd269b1e25ff64` |
| `ServerStorage.Ruina` | ModuleScript | 159 | `bf1a7c94b1e20dd3a05d556b5a7577207ddf87f6cdbb4d75c445384991331283` |
| `ServerStorage.Rutas` | ModuleScript | 37 | `42ef944bea6d77f6d5f480bbea5fcbf981f8df216c7c4d62630cf55386169ea2` |
| `ServerStorage.Sala` | ModuleScript | 40 | `c48889e920cd099a7f77989a6e6c8181716cb04f83e20ce22b3b4e241d0495a2` |
| `ServerStorage.Secretos` | ModuleScript | 177 | `1ec6c4b7328b62cb47c3e904709f4f765f08fc69c96af981778aa7240f7155bd` |
| `ServerStorage.Tienda` | ModuleScript | 302 | `2039505b7291be7203b20ec005bf9de39041d833efe0c73b41f96735f6de1e9f` |
| `ServerStorage.Vestuario` | ModuleScript | 162 | `3f5a4a53b6055152e64b2df70bc6644b660edbecf6cb2e2b0dc27a5ca38d3e72` |
| `StarterPlayer.StarterPlayerScripts.Interfaz` | LocalScript | 592 | `9fbe8cd017e8451a1931ce825006a0768647a1b31aa0c55ed14fa87f25be79dc` |

## Safety isolation in the clone

- `ReplicatedStorage.Catalogo` sets `propio = game.GameId == 10790258069`, `simulacion = studio or (propio and entorno == "Prueba")`, and `ventas = propio and not studio and valid and entorno == "Produccion"`. Any local `.rbxlx` or newly created test experience automatically runs without real Robux charges.
- `ServerStorage.Progreso` sets `demo = RunService:IsStudio() or game.GameId == 0`, skipping writes to `DataStoreService("FeriaInvierno_01")` in Studio and local places. If publishing the clone to a separate live test experience (`GameId ~= 0`), update the DataStore name in that clone before testing online persistence if you want complete DataStore isolation.

## Phase 4 status (Casa 2 • Juegos de Ceredy — done)

- Added reusable, abstract, `--!strict`, `<= 100` line GameFramework capability **`SurvivalGames`** (`shared/init.lua`, `shared/SessionTypes.lua`, `shared/Session.lua`, `shared/Ranking.lua`) + headless spec `tests/capabilities/SurvivalGames.spec.luau`:
  - Non-repeating game pool (`usedGames`, `remainingGames`, `pickGame`).
  - Win evaluation (`last_standing` for 2+ players or `survived_all` after `targetRounds` games).
  - Deterministic per-match ranking leaderboard (`alive` -> `roundsSurvived` -> `score` -> `name`).
- `src/games/escapa-pueblo-test/shared/Game.lua` now composes **14 capabilities** (`+SurvivalGames`).
- Added the new **Puerta Violeta (`Casa 2`)** survival minigame mode inspired by the reference video ("Juegos de Ceredy"):
  - `shared/CeredyGames.lua` — 6 distinct non-repeating minigames (`rps`, `blink`, `dice`, `riddle`, `ttt`, `race`), target `5` rounds, including the `MURCIÉLAGO` riddle.
  - `server/Modules/CeredyArena.lua` — dedicated `ArenaCeredy` (`Vector3.new(0, 2, 950)`) with dark-violet backdrop, `REGLAS` board, race lane, giant Ceredy figure, Plaza `CeredyGuia`, and glowing violet guide arrows.
  - `server/Modules/CeredyMatch.lua` — opens `Casa 2` (removes `Clausura` planks, updates marquee to `JUEGOS DE CEREDY`, adds `ProximityPrompt`), runs lobby/picker/play/result/ranking server-authoritatively, and awards coins/XP via `Economy` and `Progress`.
  - `shared/CeredyUI.lua` — built with `CustomHudKit` primitives: non-repeating picker (played games crossed out with diagonal red cross-bars), smooth live UI for all 6 minigames, and **Ranking de la Partida** podium.
- Wired `Round.lua` to skip Red Door checks while `EnCeredy == true` so both doors operate independently.
- Built `Escapa de este pueblo - Framework v4.rbxlx` (`49,619,558` bytes, `101` scripts, `0` duplicate referents). Verified in Studio Play mode: `14/14` capabilities booted, `0` errors, `SurvivalGames` assertions passed inside Studio Luau, `Casa 2` opened visually, and Picker UI captured and polished (replaced missing `✕` glyph with crisp diagonal red bars, raised backdrop & `ZIndex`, moved arena away from Plaza hills).

## Phase 3 status (13 composed capabilities — done)

- Extracted 7 more abstract, reusable, `--!strict`, `<= 100` line GameFramework capabilities (zero hardcoded game titles, texts, or IDs) and pure Luau specs in `tests/capabilities/`:
  - `Pathfinding` (`Graph.lua` — nearest node, BFS shortest path, predicate grid builder)
  - `RoomVote` (`VoteMath.lua` — cylindrical zone presence, majority tally with default tie-break, integer option check)
  - `ReceiptLedger` (`Reservation.lua` — idempotent receipt ledger, TTL consumable reserve/confirm/refund/recovery)
  - `FlightController` (`FlightMath.lua` — bounded vertical altitude, dt-clamped step, ground landing check)
  - `StalkerAI` (`ChaseMath.lua` — segment projection distance, catch radius with furniture reach override, lure expiry)
  - `HidingSpots` (`StealthMath.lua` — timed shield check/extension, scent detection range, safe-spot cooldown)
  - `CustomHudKit` (`client/init.lua` + `client/Primitives.lua` — theme-agnostic UI primitive factory with zero overlays)
- `src/games/escapa-pueblo-test/shared/Game.lua` now composes **13 capabilities**: `Persistence`, `Economy`, `Progress`, `Timers`, `MatchPhases`, `Locale`, `Pathfinding`, `RoomVote`, `ReceiptLedger`, `FlightController`, `StalkerAI`, `HidingSpots`, `CustomHudKit`.
- Wired `Rutas.lua`, `Sala.lua`, `Tienda.lua`, `Round.lua`, and `Interface.lua` directly to these framework capabilities while keeping 100% identical v25 visuals, audio, map, texts, prices, and gameplay.
- Built `Escapa de este pueblo - Framework v3.rbxlx` (`49,559,746` bytes, `93` scripts, `13,754` referents, `0` duplicates) from the untouched v25 original + official `rojo build`.
- Verified in Roblox Studio Play mode: `Runner` boots 13 server & 13 client capabilities with 0 errors, all pure capability checks passed live inside Studio Luau, title & Plaza HUD screenshots match v25 identically.
- Note on repo rules: game-specific content (Spanish UI strings, exact `El Señor Rojo` / `La Puerta Roja` geometry, map builders, Robux product IDs) stays under `src/games/escapa-pueblo-test/` per `docs/specs/2026-09-27-roblox-gameframework-design.md` Rule 3 ("The framework knows no concrete game").

## Phase 2 status (done)

- Added two abstract, reusable, `--!strict`, `<= 100` line GameFramework capabilities (plus pure Luau specs in `tests/capabilities/`):
  - `Locale` (`shared/init.lua`, `shared/Translator.lua`, `client/init.lua`) — multi-language dictionary parsing, `%s` interpolation, live `TextLabel` binding, and cycling.
  - `MatchPhases` (`shared/init.lua`, `shared/PhaseMath.lua`, `server/init.lua`) — authoritative match phase transitions, round counter, deadline tracking, and `PhaseChanged` remote via `ctx.Remotes.server`.
- Composed 6 real capabilities in `src/games/escapa-pueblo-test/shared/Game.lua`: `Persistence` (`Memory` backend, `EscapaPuebloTest_v1`), `Economy`, `Progress`, `Timers`, `MatchPhases`, and `Locale`.
- Migrated all 31 runtime game modules (`14` shared, `15` server modules, `Round.lua`, `Interface.lua`) into `src/games/escapa-pueblo-test/`, wired `Idiomas` directly to `Locale`, mirrored `Progreso` coin/stat mutations into `Economy`/`Progress`, and wired `Round` phase/round changes into `MatchPhases`/`Timers`.
- Refreshed `projects/escapa-pueblo-test.project.json` with `scripts/new-game.sh --refresh EscapaPuebloTest` (keeping `Lighting.Technology = Voxel`).
- Built `Escapa de este pueblo - Framework v2.rbxlx` (`49,541,808` bytes, `0` duplicate referents across `13,739` instances) by removing all `37` legacy top-level scripts (`Ronda`, `Interfaz`, legacy `ReplicatedStorage`/`ServerStorage` modules) and merging the official `rojo build` output (`76` scripts). Only `ReplicatedFirst.Llegada` (loading curtain) and `ServerStorage.HistorialDeCambios` (doc module) remain outside `Framework`/`Games`.
- Verified in Roblox Studio Play mode: `Runner` boots 6 server & 6 client capabilities with 0 errors, `Partida` and `MatchPhases` remotes/attributes live, `Locale` cycles `ES -> EN -> PT -> ES`, Plaza spawns and renders identically to Phase 1 baseline.
- Verified locally with Rokit (`rojo 7.7.0`, `stylua 2.5.2`, `selene 0.31.0`, `wally 0.3.2`): `0` contract guard violations, `0` Selene errors/warnings, StyLua clean on new capabilities/specs/hosts, `rojo build` exit 0. Original v25 `.rbxlx` SHA-256 unchanged.
- Still pending: install `luau`/`node` to run the full `scripts/verify.sh`, configure `git user.name`/`user.email` to commit and share `feat/escapa-pueblo-test`, and run a full multi-player round playtest inside Studio/beta before any production migration.

## Planned capability mapping (incremental phases)

| Escapa de este pueblo v25 | GameFramework target | Notes |
|---|---|---|
| `Ronda` (phase loop, timers, spawn) | `Round` / `Timers` | Keep `PuertaRoja` phase rules identical |
| `Progreso` (coins, XP, levels, DataStore lock) | `Economy`, `Progress`, `Persistence` | Keep `FeriaInvierno_01` key compatibility and lock TTL |
| `Catalogo`, `Productos`, `Tienda` (passes, consumables, receipts) | `RobuxStore`, `Shop`, `Inventory` | Preserve reservation/recovery semantics for `Continuacion`, `Luz`, `Luna` |
| `Acecho`, `Medianoche`, `Refugios`, `Secretos` | `Enemies`, `Stealth`/new hiding capability | Server-authoritative chase and wall-separation raycasts |
| `Feria`, `Vestuario`, `Regalos` | `Shop`, `Cosmetics`/new flight capability | Flying carpet smoothing stays client-side with server bounds |
| `Ruidos`, `Ecos`, `Gesto` | `Audio`, `Emotes` | Reuse existing Aura67 Games audio ID (`75940998032458`) |
| `Interfaz`, `Panel`, `FeriaUI`, `Suspenso`, `Idiomas`, `Nevada` | `Ui`, `Hud`, `Feedback`, `Environment` | Port ES/EN/PT strings verbatim and compare visually side-by-side |
