# Grow a Brainrot Egg! [METEOR] — v1.0.0 Launch Checklist

## 1. Experience & Account Summary

- **Owner:** `Aitooor1999` (`UserId: 9648253642`) — personal account only.
- **Current Build:** `v3.0.0-alpha1` (`src/games/grow-brainrot-egg/shared/Version.lua`).
- **DEV Experience:** `Grow a Brainrot Egg! [☄️ METEOR] DEV`
  - `universeId`: `10791950585`
  - `placeId`: `92895541223483`
  - Config: `projects/grow-brainrot-egg-dev.publish.json`
- **Production Experience:** `Grow a Brainrot Egg! [METEOR]` (unpublished until final QA and real monetization IDs are set).
  - Config: `projects/grow-brainrot-egg.publish.json`
- **Rule:** Never reuse DEV GamePass or Developer Product IDs in Production. Keep separate catalogs per universe.

---

## 2. GamePasses (8) — Paste IDs into `shared/MonetizationIds.lua`

Create these 8 GamePasses in Creator Dashboard under the target universe, then paste each numeric ID into `src/games/grow-brainrot-egg/shared/MonetizationIds.lua`:

| Key | Label | Price (R$) | In-Game Effect |
| --- | --- | --- | --- |
| `x2_luck` | x2 Luck | 99 | Permanent x2 hatch luck multiplier (stacks with Friend Boost & enchants). |
| `x4_luck` | x4 Luck | 299 | Permanent x4 hatch luck multiplier for rare creatures and mutations. |
| `triple_hatch` | Triple Hatch | 199 | Hatch up to 3 eggs at once per interaction. |
| `super_magnet` | Super Magnet | 149 | Unlocks Auto-Sell and Auto-Smash toggles in Pet Options. |
| `x2_coins` | x2 Coins | 249 | Permanent x2 coin gain from all sources. |
| `x2_damage` | x2 Damage | 199 | Permanent x2 pickaxe damage against plot meteors and the Mega Meteor Boss. |
| `vip` | VIP Tag+Aura | 349 | VIP tag, golden aura, and access to the 30-minute VIP Chest in Cosmic Plaza. |
| `super_speed` | Super Speed | 149 | Permanent movement speed boost across the plaza and plots. |

---

## 3. Developer Products (12) — Paste IDs into `shared/MonetizationIds.lua`

Create these 12 Developer Products in Creator Dashboard under the target universe, then paste each numeric ID into `src/games/grow-brainrot-egg/shared/MonetizationIds.lua`:

| Key | Label | Price (R$) | In-Game Effect |
| --- | --- | --- | --- |
| `instant_hatch` | Instant Hatch | 19 | Completes active egg incubation immediately. |
| `server_meteor_shower` | Meteor Shower | 99 | Triggers a 60-second physical Server Meteor Shower event for everyone. |
| `server_glitch_boss` | Glitch Boss | 149 | Spawns a special Glitch Mega Meteor Boss event for the server. |
| `boost_x5_15m` | x5 Boost 15m | 49 | Grants a temporary x5 coin/luck boost for 15 minutes. |
| `boost_x10_30m` | x10 Boost 30m | 129 | Grants a temporary x10 coin/luck boost for 30 minutes. |
| `skip_rebirth` | Skip Rebirth | 79 | Completes a rebirth immediately without spending the coin requirement. |
| `secret_egg_pack` | Secret Eggs x3 | 199 | Grants 3 Secret Eggs directly into the player inventory. |
| `spins_x5` | 5x Spins | 79 | Adds 5 spins for the Cosmic Plaza Spin Wheel. |
| `season_pass_premium` | Season Pass | 299 | Unlocks the Premium Season Pass reward track. |
| `skip_pass_tier` | Skip Tier | 39 | Advances the player Season Pass by 1 tier (10 XP). |
| `flash_sale` | Flash Sale | 149 | Claims the rotating Flash Sale bundle reward. |
| `gift_vip` | Gift VIP | 349 | Gifts VIP to another player (or grants 2 Secret Eggs if recipient already owns VIP). |

---

## 4. Storefront Art Assets

Status: **ready (in-engine Studio hero renders captured & cropped)** — saved under `assets/storefront/` (`thumbnail_1.png` 1920×1080, 16:9 and `icon.png` 512×512, 1:1). Optional AI-generated replacement prompts remain below if desired once image capacity returns:

- **Game Icon (1:1):** `assets/storefront/icon.png`
  > Vibrant Roblox 3D-style square game icon (1:1 aspect ratio) for "Grow a Brainrot Egg!": a glowing neon cosmic galaxy egg cracking open with rainbow-purple plasma energy and a cute stylized cartoon brainrot dino/cat creature peeking out, a flaming cyan-magenta meteor streaking across a starry cosmic background, ultra-clean vibrant arcade Roblox thumbnail style, bold central focal point, NO text or letters.
- **Main Thumbnail (16:9):** `assets/storefront/thumbnail_1.png`
  > Vibrant Roblox 3D-style widescreen promotional thumbnail (16:9 aspect ratio) for "Grow a Brainrot Egg!": a glowing cosmic floating plaza island with neon bridges, a meteor shower of glowing purple and gold meteors raining down, a giant cracking galaxy egg on a glowing pedestal, cute colorful cartoon brainrot pets orbiting a blocky stylized character holding a glowing neon pickaxe, high-contrast vibrant purple/cyan/gold arcade lighting, NO text or letters.

---

## 5. Store Descriptions (Copy-Paste)

**ES**

> ☄️ Rompe meteoritos, abre huevos y descubre criaturas Brainrot que ganan monedas incluso cuando te desconectas. Mejora tu pico, encanta tus herramientas y reúne a tus 12 favoritas en la parcela.
>
> 🌌 Los viernes y sábados hay más clima mutante. Únete al combate contra el Megameteorito, abre los cofres gratis y VIP de la plaza y busca el Glitch Cat secreto.
>
> 🎁 En Premios, canjea `METEOR` por 2 giros y `RELEASE` por 3.

**EN**

> ☄️ Smash meteors, hatch eggs and discover Brainrot creatures that earn coins while you're away. Upgrade your pickaxe, roll enchants, and show off your top 12 creatures on your plot.
>
> 🌌 Fridays and Saturdays bring extra mutant weather. Team up against the Mega Meteor, claim the Free and VIP chests in Cosmic Plaza, and hunt for the secret Glitch Cat.
>
> 🎁 Open Rewards and redeem `METEOR` for 2 spins and `RELEASE` for 3.

---

## 6. Analytics Onboarding Funnel (`FunnelTracker`)

Verify all 5 steps appear in Creator Dashboard → Analytics → Onboarding Funnel after live DEV testing:

1. `Joined` (on `PlayerAdded`)
2. `FirstMeteorSmashed` (in `server/MeteorDamage.lua`)
3. `FirstEggHatched` (in `server/Hatching.lua`)
4. `FirstToolUpgraded` (in `server/ShopIncubator.lua`)
5. `FirstRebirth` (in `server/ShopIncubator.lua`)

---

## 7. Publishing Steps (DEV → Production)

### A. Publish to DEV (`10791950585` / `92895541223483`)
1. Run `rojo build projects/grow-brainrot-egg.project.json -o projects/grow-brainrot-egg.rbxl`.
2. Open `projects/grow-brainrot-egg.rbxl` in Roblox Studio logged in as `Aitooor1999`.
3. Confirm `ReplicatedStorage.SkinsR15` contains rigs `1` through `7`.
4. Use **File → Publish to Roblox As...** and select **`Grow a Brainrot Egg! [☄️ METEOR] DEV`** (`92895541223483`).
5. Ensure **Enable Studio Access to API Services** is ON in DEV Game Settings → Security.
6. Run live QA: persistence (`EggStudio_v1`), offline income, 2-player Friend Boost + trade + boss payout, mobile (`667x375`) and gamepad tabs, and `ReceiptLedger` retry test.

### B. Publish to Production (`Grow a Brainrot Egg! [METEOR]`)
1. Create the 8 GamePasses and 12 Developer Products in the **Production** universe.
2. Paste the **Production** IDs into `src/games/grow-brainrot-egg/shared/MonetizationIds.lua`.
3. Rebuild `.rbxl` and verify `scripts/verify.sh` returns `VERIFY OK`.
4. Open the rebuilt `.rbxl` in Roblox Studio and use **File → Publish to Roblox As...** → **`Grow a Brainrot Egg! [METEOR]`**.
5. Upload `assets/storefront/icon.png` and `assets/storefront/thumbnail_1.png`, paste the ES/EN descriptions, and keep **Studio Access to API Services** OFF on Production.
6. Smoke-test a live join, hatch, meteor smash, chest claim, and verify the 5 funnel steps fire cleanly.
