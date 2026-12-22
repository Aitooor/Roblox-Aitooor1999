# Grow a Brainrot Egg! — DEV checks

Private DEV belongs to MOKUVA (302986171). Match universe 10791950585
and root place 92895541223483 before saving. The place itself may have the
default localized name. The universe display name is the player-facing title.
Private production belongs to the same group, with universe 10792505334
and root place 86391078640989. Keep the two product catalogs separate.

## v10 progression

Start with 75 coins and a free Meteor Egg. Feed the nest before the first
rebirth, break a Crystal Canyon meteor before the second, then help defeat
the boss. These three goals repeat. Each rebirth keeps pets, resets coins
to 75, grants a Crystal Egg and advances the current goal.

Test purchases on isolated DEV data. The server owns the price and the
pending confirmation. Check cancellation, replay, loss of funds, restored
zone access and friend income. The physical map in Cloud DEV is canonical.
The Rojo release includes its version 88 map, navigation anchors, clouds,
lighting effects and pet meshes. Re-export these assets after changes in Studio.

## Persistence and purchases

- Studio uses EggStudio_v1. Live sessions use Egg_v1. Both are scoped to
  the current universe. Simulated Studio rewards must stay isolated.
- Studio needs API Services enabled on DEV to test real writes. A memory-only
  warning means the run cannot establish persistence. The framework leaderboard
  also needs API access. Do not enable Studio access on production for this test.
- Verify a join, first hatch, 60-second autosave, exit, rejoin and offline
  earnings. Check sparse avatar flags and claimed rewards. Rejoin wearing
  avatar 1. Try an overlapping load and stale save with a fake store.
- ReceiptLedger marks the purchase in the profile. Retried receipts must
  save successfully before acknowledgement. Exercise failure, redelivery
  and reconnect in DEV before setting any sale IDs.
- Each universe has eight game passes, 24 fixed-value coin products (six
  amounts at four price levels) and ten active developer products: both
  boosts, skip rebirth, secret egg pack, spins, premium season access, tier
  skips and the three Robux avatars. Five other catalog products remain
  unavailable pending their activation and delivery checks.
  The first track uses 10 XP per tier. Claims are separate for each track.
  Before a season reset, migrate the claim keys and XP together. A redundant
  receipt already in flight grants one secret egg. Gift VIP grants two secret
  eggs when VIP is already owned. Verify these compensations before activating
  its sales. Use distinct catalogs per universe. Never copy a DEV purchase ID
  into production.
- DEV version 96 and production version 9 passed isolated Studio receipt
  simulations for all 34 active developer products in each universe, including
  rejected fulfillment, a failed save and duplicate receipt delivery. These
  tests used fresh in-memory profiles and did not spend Robux.

## Studio results on private DEV

- EggStudio_v1 saved a Pizza Dino at 95 CPS after one minute. Exit saved
  4,490 coins and released the lease. Rejoining restored the creature, one
  meteor egg, Star Explorer and offline income.
- A locked equip request for 7 left 1 equipped. Buying Crystal Miner cost
  1,500 coins. It walked upright, had an aura and survived respawn as skin 2.
- A regular meteor gave one essence. A boss hit reduced HP from 850 to 845.
  The first build had the plaza cylinder standing on edge. With the cylinder
  fixed and the plaza built before startup, the character spawned on the pad.
- Studio logged asset representation warnings. Check the rendered rigs on
  devices before release.

## Studio checks and audio credits

- Neon Cyber Cat (3) equipped and walked upright. The test restored skin 1.
- Simulated shoulder inputs cycled through all seven tabs. Focus survived
  state refreshes on every tab. Physical controller testing is pending.
- Free Creator Store audio loaded in DEV. Music paused and resumed with
  the HUD button. Hit pitch rose from 1 to 1.11 over three simulated hits.
- Exported Glitch Overlord (`6.rbxm`, 574 KB) and Galaxy Dragon Knight
  (`7.rbxm`, 595 KB) via `generate_avatar` (`npc`, `dynamicHead=false`) and
  saved all 7 rigs (`1`..`7`) to `ReplicatedStorage.SkinsR15` in DEV (v32).
- `v0.6.0-beta` live Studio Play QA passed on the rebuilt local `.rbxl`:
  Cosmic Plaza, Boss Arena ring, neon bridges (`PLOT 1`..`6`), stalls
  (`TOOLS`, `EGGS`, `FUSE`, `AVATARS`, `REBIRTH`, `SPIN WHEEL`), 12 prompts
  with `OpenTab` attributes, Spanish HUD, and all 7 R15 skins (`6` and `7`
  visually verified upright, R15 `HipHeight` 3.10 and 2.75).
- Fixed `ProfileStorage.lua` to wrap `DataStoreService:GetDataStore` in
  `pcall`, enabling unpublished local `.rbxl` files to run in memory-only
  mode instead of crashing bootstrap.
- `v0.7.0-beta` added physical Server Meteor Shower (`ShowerRules`,
  `MeteorShower`, 60s event + auto-trigger every 10m + Store trigger),
  player-to-player Social Gifting (`GiftCatalog`, `GiftService`, `GiftPanel`,
  `SendGift`), 3D animated Spin Wheel VFX (`WheelSpinVfx`), 12-language
  event/gift i18n (`LocaleEvents`), and `667x375` mobile sidebar scaling.
- `v0.8.0-beta` added permanent Mastery ranks (`MasteryCatalog`,
  `MasteryService`, `MasteryCards`), Pet Manager (`PetSort`, `PetManager`,
  `PetActions` keeping all mutated pets), ambient shooting stars (`SkyMeteors`),
  Boss victory confetti (`BossVictoryVfx`), and 12-language i18n (`LocaleMastery`).
- `v0.9.0-beta` added Friend Boost (`FriendBoost`, `FriendBoostService`),
  3D Plaza reward chests (`ChestRules`, `ChestService`: Free 1h + VIP 30m),
  Pickaxe Enchants (`EnchantRules`, `EnchantService` wired into damage/coins/luck),
  and 12-language i18n (`LocaleV9`).
- `v1.0.0-rc1` wired live Friend Boost into `PlayerState` + `StatusBanner`,
  added 3D chest countdown labels (`ChestTimers`), added onboarding analytics
  funnel (`FunnelTracker`), and passed the full RC1 catalog/i18n audit
  (`EggReleaseCheck.spec.luau`, `EggEconomyBoosts.spec.luau`).
- `v1.0.0-rc2` completed all 5 onboarding funnel steps (`Joined`,
  `FirstMeteorSmashed`, `FirstEggHatched`, `FirstToolUpgraded`, `FirstRebirth`),
  wired live Friend Boost into `Hatching.lua` luck, and added
  `docs/LAUNCH-CHECKLIST-V1.md` (storefront art prompts ready; generation
  pending image server capacity).
- `v1.0.0-rc3` added top modal tab strip with luminous active underline,
  `LB`/`RB` hints, click-outside backdrop (`ModalTabs`), dynamic tab titles,
  sidebar notification badge dots (`BadgeRules`), 3D plaza stall/incubator
  localization (`PlazaLocalizer`), and 12-language chest toast messages
  (`LocaleV10`, `ChestService`).
- `v2.0.0-alpha1` overhauled the 3D world, glossy arcade UI, and tactile VFX:
  twilight-sunset lighting (`CosmicLighting` + SunRays/ColorCorrection),
  multi-tier floating cosmic islands with grass rims, cliffs, trees, crystal
  clusters, obelisks, waterfalls, and 6 sky islands (`WorldScenery`,
  `WorldPrimitives`, `PlotBuilder`, `PlotDecor`), glossy cards (`CardBuilder`,
  `UiTheme.gloss`), 2-column arcade icon sidebar (`HudBar`), glossy stat pills
  and Boss HP bar (`HudController`), 3D welded pickaxe with swing tween and
  enchant sparkles (`ToolVisual`), and magnetic gold coin orbs (`CoinOrbs`).
- `v2.0.0-beta1` upgraded to bright daylight Cosmic Island (`CosmicLighting`
  with volumetric `Clouds` & `SunRays`), 3 Rebirth-gated progression islands
  (`RebirthZones`, `RebirthZoneBuilder`), PBR mesh loader (`MeshHelper` mapped
  to `ReplicatedStorage.GameMeshes`), live 3D `ViewportFrame` card previews
  (`ViewportPreview`), zero-emoji vector badges (`UiIcons`), 12 following &
  auto-attacking Brainrot pets (`PetFollowCombat`, `PetDamageService`), 3D
  cinematic egg hatch (`HatchCinematic3D`), and `CRIT x3!` hits
  (`MeteorDamage`, `HitFeedback`).
- `v2.1.0-beta1` exported all 7 sanitized 3D models to `assets/meshes/*.rbxm`
  (`CosmicTree`, `CrystalCluster`, `RewardChest`, `BrainrotEgg`,
  `CosmicPickaxe`, `BrainrotPet`, `MeteorRock`), added 6 animated R15 Plaza
  shopkeeper NPCs (`PlazaNpcs`), replaced the plain boss sphere with the
  sculpted `MeteorRock` + hollow 16-segment neon plasma rings (`BossVisual`),
  upgraded all 9 sidebar tiles to live spinning 3D `ViewportFrame` icons
  (`UiIcons`, `HudBar`), added `TestOpenTab` QA hook (`ModalPanels`), verified
  live in Roblox Studio with screenshots (`0` `GrowBrainrotEgg` errors), and
  generated clean storefront PNGs (`assets/storefront/thumbnail_1.png` &
  `icon.png`).
- `v3.0.0-alpha1` total kid-friendly redesign: sunny stylized daylight
  (`CosmicLighting`: `GlobalShadows = true`, `ShadowSoftness = 0.25`, clean
  sky `StarCount = 0`, no pink climate wash in `RetentionEvents`),
  non-destructive `MeshHelper` multi-part colors, real `Workspace.Terrain`
  island with 3D grass, sand, ocean, and wooden bridges (`TerrainIsland`),
  side-placed chests (`ChestService`), clean no-black-box floating signs
  (`WorldPrimitives`), 100% physical floor pads (`FloorPads`, `FloorPadActions`,
  `ZoneGates`), open-world `MeadowMeteors` + free proximity `AutoSmash`
  (active tap = `x2` crit), animated ground `GuideBeam`, and ultra-clean
  3-button HUD (`MASCOTAS`, `AVATARES`, `TIENDA`; Boss bar hidden when idle).
  Note: open Studio was connected to cloud DEV (`92895541223483`, older v0.5
  snapshot); open rebuilt `projects/grow-brainrot-egg.rbxl` locally to run
  live `v3.0.0-alpha1` visual QA & publish to DEV.

- [Metal Bat Hit](https://create.roblox.com/store/asset/114303603199822) by GleonoffG
- [Rock Explosion 1](https://create.roblox.com/store/asset/112627943804905) by GleonoffG
- [heartbeat](https://create.roblox.com/store/asset/139459003161851) by vinndication
- [Badge Fanfare (victory.wav) - ROBLOX](https://create.roblox.com/store/asset/3454671965) by blepod
- [retro coin pickup sound effect powerup](https://create.roblox.com/store/asset/93529351909119) by Greengem353
- [UI_3_Clicks_02_Hover](https://create.roblox.com/store/asset/139719503904449) by CoreCraft Studio
- [robot warning alarm](https://create.roblox.com/store/asset/104467068733170) by Real_TankTonk
- [Galactic Market](https://create.roblox.com/store/asset/85922328966318) by DistrokidOfficial

## Store description drafts

**ES**

☄️ Rompe meteoritos, abre huevos y descubre criaturas Brainrot que ganan monedas incluso cuando te desconectas. Mejora tu pico y reúne a tus 12 favoritas en la parcela.

🌌 Los viernes y sábados hay más clima mutante. Únete al combate contra el Megameteorito y busca el Glitch Cat secreto.

🎁 En Premios, canjea METEOR por 2 giros y RELEASE por 3.

**EN**

☄️ Smash meteors, hatch eggs and discover Brainrot creatures that earn coins while you're away. Upgrade your pickaxe and show off your top 12 creatures.

🌌 Fridays and Saturdays bring extra mutant weather. Team up against the Mega Meteor and hunt for the secret Glitch Cat.

🎁 Open Rewards and redeem METEOR for 2 spins and RELEASE for 3.

## Event schedule

From Friday 00:00 through Sunday 00:00 UTC, the clear slot features
Gold Rain, Neon Storm, Galaxy Eclipse or Glitch Surge in weekly rotation.
The first Friday of the Unix epoch starts the Gold Rain cycle.
The star marks the extra slot. Public title changes are separate.

## Release checks

- After rebuilding the plaza in Studio, run `scripts/studio/build-physical-leaderboards.luau`
  in Edit mode. Check three clear travel lines to each plot bridge (center and
  3 studs either side) and verify that the four screens render live player data
  in Play. The physical leaderboards rank players in the current server.
- Check the compact HUD in landscape phone mode and the emote wheel with a
  simulated console controller. D-pad Down opens the wheel, Left/Right moves
  between slots, A plays the selected emote and Y opens the paginated catalog.

- Export each generated rig as assets/skins/<id>.rbxm before rebuilding.
  Rojo maps that directory to ReplicatedStorage.SkinsR15.
  Verify SkinsR15 children 1 through 7, upright movement, respawn,
  aura attachment and locked skin rejection.
- Repeat the 667 x 375 landscape test, gamepad navigation and two-player
  plot isolation, boss payout and trading tests. Check server and client logs.
- Keep production unpublished until the release passes these checks.
