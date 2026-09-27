# How to publish a game

Shipping is two commands. Everything the framework can do is done by tooling; the only thing it cannot do
for you is **create the experience** and **make an API key** — those are Roblox account actions.

- Design: [`../specs/2026-09-27-roblox-gameframework-design.md`](../specs/2026-09-27-roblox-gameframework-design.md) (§8.1 lists every endpoint used here)

---

## 1. The one human step

1. Create the experience in the [Creator Dashboard](https://create.roblox.com/dashboard/creations) and copy
   its **place id** — the number in the game's URL (`roblox.com/games/<placeId>/<name>`). The universe id is
   **not** needed: it is a public lookup from the place id, and the scripts do it themselves.
2. Write the place id, **and nothing secret**, into `projects/<slug>.publish.json`:

```json
{
  "placeId": 0,
  "name": "Orb Rush",
  "description": "Collect glowing orbs, earn coins and spend them on upgrades."
}
```

`universeId` is still accepted, and `ROBLOX_PLACE_ID`/`ROBLOX_UNIVERSE_ID` override both, but a project
that carries only the place id is the shorter way and the one the scripts expect.

3. Create an Open Cloud **API key** with the `universe:read`, `universe-places:write`, `asset:read` and
   `asset:write` scopes, and store it in the keychain — never in a file, never in the repo:

```bash
security add-generic-password -U -s roblox-open-cloud -a "$USER" -w
```

The command prompts for the key, so it never lands in the shell history. If the key has an IP allowlist,
it must include the machine that publishes.

A key can **not** create an experience: `universeId` and `placeId` exist first, and that is the one human
step. Nor can a key be used to find them — there is no listing call that returns a user's experiences.

The scripts read the key from `ROBLOX_API_KEY` first and from the keychain second, so either works. The key
is never written, never logged and never printed.

## 2. Dry run first

Both commands have a dry run that **needs no credentials** and touches nothing:

```bash
node scripts/publish.mjs --dry-run
node scripts/storefront.mjs --dry-run
```

They print the build they would run and every request they would send. If the dry run looks right, the real
run does exactly that.

## 3. Publish the place

```bash
node scripts/publish.mjs
```

It builds `projects/<slug>.project.json` with Rojo and posts the result as a new **place version**
(`POST /universes/v1/{universeId}/places/{placeId}/versions?versionType=Published` — the `versionType`
parameter is **required**, and `Published` is what makes the place live to players). The ids come from
`projects/<slug>.publish.json` (the environment can override them). The previous versions stay in Roblox's
version history, so a bad publish is reversible from the dashboard.

## 4. Push the storefront

```bash
node scripts/storefront.mjs
```

It **generates the art in code** and pushes what the API can take:

- the **name and description** from `projects/<slug>.publish.json`
  (`PATCH /cloud/v2/universes/{universeId}`);
- nothing else — and the script says so.

**Roblox has no API for the main icon or for the thumbnails.** This is worth writing down, because it is the
one thing this tooling cannot finish, and it was measured rather than assumed:

- `POST /legacy-game-internationalization/v1/game-icon/games/{universeId}/language-codes/{code}` is a
  **localization** endpoint: it only sets art _per translated language_. The accepted codes are bare
  (`es`, `en`, `pt` — `en-us` is rejected with `Invalid language code`), and the experience's **source
  language** is refused outright with `You can't update translations for source language`.
- There is no route without a language code (`404`), and no Open Cloud route for art at all: universe
  `thumbnails`, `icon` and place `icon` all answer `404`.

So the script **writes the PNGs to disk** instead and prints where they go:

```
art: build/storefront/<slug>/icon-512.png (512x512) — drag it in; the API cannot upload it
```

Dropping them into the experience's page in the Creator Dashboard is the one human step that is left, and it is
not avoidable by any key or scope.

**What actually decides whether a game shows up is `visibility`, not the icon — measured, after getting it
wrong.** Coin Rush was listed publicly (`games.roblox.com/v1/games?universeIds=...` answered its name and
`rootPlaceId`) **before it had any icon**, while Orb Rush answered `[TITLE UNAVAILABLE]` with
`rootPlaceId: 0` because its universe was still `PRIVATE`. A new experience is created private, and
`visibility` is **read-only** over Open Cloud: `PATCH /cloud/v2/universes/{universeId}` with
`{"visibility":"PUBLIC"}` (with or without `?updateMask=visibility`) answers `200` and leaves it `PRIVATE`.
Flipping it is a dashboard action, and it is the one that gates everything else — the icon is what a player
sees _after_ they can see the game at all.

There is no image editor in the loop: the pixels come from `scripts/lib/art.mjs` and the PNG is encoded by
`scripts/lib/png.mjs`, both covered by tests. Changing the look means changing code, not re-exporting a file.

**`visibility` cannot be set either.** `PATCH /cloud/v2/universes/{universeId}` accepts `displayName`,
`description` and the platform flags, but sending `visibility: "PUBLIC"` (with or without
`?updateMask=visibility`) comes back still `PRIVATE`. The public/private switch is a dashboard action.

## 4b. Selling something (Robux)

A pass or a product is **data in the game's manifest**, and its `AssetId` is the only thing you create in the
dashboard. Nothing here uploads or spends.

```lua
Monetization = {
    Passes = {
        -- A pass grants a passive effect the game already understands. "Coins" is the
        -- multiplier Economy applies to every grant.
        { Id = "DoubleCoins", Name = "x2 coins", AssetId = 123456789, Effect = "Coins", Value = 2 },
    },
    Products = {
        { Id = "Coins100", Name = "100 coins", AssetId = 987654321, Coins = 100 },
    },
},
```

- A **pass** is bought once and checked with `ownsPass`; with `Effect`/`Value` it also grants something
  (`Economy` reads the highest `Value` for the `Coins` effect).
- A **product** is a consumable and is paid through the receipt ledger: each `PurchaseId` is granted exactly
  once, ever (a replayed receipt is confirmed and pays nothing).
- **An entry needs its `AssetId`.** Create the pass or product in the dashboard first and paste its id; while
  you have not, leave `Passes`/`Products` **empty** (the game then sells nothing and says so once at boot)
  rather than declaring an entry with a placeholder — a missing or zero `AssetId` is refused, because a pass
  that cannot be bought is worse than no pass at all.
- The funnel and the economy events are reported automatically (`Analytics`), so once the game is public you
  can read where players stop.

## 5. What costs money, and what does not

- **Free:** hosting and joining, publishing a place version, DataStores, Open Cloud, `AnalyticsService`, and
  **image uploads** (the icon and thumbnails this tooling sends).
- **Costs Robux:** uploading **audio**. The framework therefore never uploads audio — a game takes it from
  Roblox's free catalogue by asset id (`Audio.Ambient`/`Audio.Sfx` in the game's manifest).
- **Platform conditions, not a fee from this tooling:** turning earned Robux into money goes through
  Roblox's **DevEx** programme, whose requirements (account standing, minimum balance, historically a Premium
  membership) are Roblox's to set.

## 6. Playtest checklist (the one thing tooling cannot do)

The gate proves the place builds and that its hosts are runnable instances (`tests/scripts/place-structure.spec.mjs`),
but it cannot watch a player. Open the place in Studio and play:

```bash
rojo serve projects/orb-rush.project.json    # then connect and press Play in Studio
```

- [ ] You spawn **on a platform** (the spawn chunk is guaranteed walkable), not falling into the void.
- [ ] Orbs float and bob on the platforms around you; the pink one is rarer and worth more.
- [ ] Collecting one shows a toast, and **both** the `coins` and `orbs` rows go up by the right amount.
- [ ] Crossing 1, then 10 orbs pays a reward (the coins jump by more than the orb's own value).
- [ ] Walking in any direction keeps generating new platforms: the world has no edge and does not repeat.
- [ ] The lighting drifts through the 240 s day/night cycle and the sky darkens.
- [ ] Leaving and rejoining keeps your coins and orbs (with Studio API access enabled; without it the
      framework falls back to memory and says so in the output).
- [ ] Stopping and restarting Play does not double your coins.

## 7. Checklist

- [ ] `projects/<slug>.publish.json` has the ids and the copy (no secrets).
- [ ] The API key is in the keychain or `ROBLOX_API_KEY`, and nowhere else.
- [ ] `node scripts/publish.mjs --dry-run` and `node scripts/storefront.mjs --dry-run` look right.
- [ ] `./scripts/verify.sh` is green.
- [ ] `node scripts/publish.mjs` published a new version.
- [ ] `node scripts/storefront.mjs` pushed the name and the description, and wrote the art files.
- [ ] The experience is **Public** in the dashboard (`visibility` cannot be set over the API), so
      `games.roblox.com/v1/games?universeIds=...` answers its name instead of `[TITLE UNAVAILABLE]`.
- [ ] The icon and the thumbnails were dragged in (the API cannot upload them).
