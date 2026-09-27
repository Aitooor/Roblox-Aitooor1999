# Roblox GameFramework — Shop, Monetization & Analytics Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give a game ways to earn and to measure: `capabilities/Shop` (spend game coins on level-based upgrades), `capabilities/Monetization` (Robux: game passes and developer products with an **idempotent** receipt ledger, so a purchase is granted exactly once) and `capabilities/Analytics` (economy events and funnels). All of it at **zero cost**: nothing but free Roblox services.

**Architecture:** Each capability is a pure model plus a server part, as in Plans 3–5. `Shop/shared/Offers.lua` owns the upgrade catalogue and its cost/level maths; `Monetization/shared/{Catalog,Receipts}.lua` own the asset-id catalogue and the once-only rule; `Analytics/shared/Funnel.lua` owns funnel normalisation. The server parts use `ctx.get(...)` for their dependencies and never touch another capability's internals.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI for headless tests, the framework from Plans 1–5.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§8 monetization and storefront, §8.1 endpoints, §6 catalog — `Shop`, `Monetization`, `Analytics`, hard rule 10 — zero cost)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees must not touch the Roblox API and must pass `luau-analyze`; pure modules never `require` each
  other (shared helpers are injected).
- A capability folder has a mandatory `shared/init.lua` descriptor plus optional `server`/`client` parts.
- **Zero cost:** only free Roblox services. No paid API, no paid hosting, and **no asset upload that costs
  Robux** — audio in particular comes from the free catalog. Image uploads (icon, thumbnails) are free and
  belong to Plan 8.
- **Server authority:** the client never decides a purchase, a price or a grant. Every receipt is validated
  and recorded on the server.
- **Idempotency:** a `PurchaseId` is granted exactly once, ever; the receipt is recorded in the profile
  (`rewards["receipt_<PurchaseId>"]`, the map the schema already migrates) *before* the grant is confirmed,
  and the grant only returns `PurchaseGranted` once it is persisted.
- Robux prices and asset ids are **data** (config), never logic; a game with no passes/products composes
  cleanly and simply sells nothing.
- The counter namespace rule from Plan 5 (counters live in `stats`, the balance in `coins`) is unchanged:
  upgrade levels are counters, and `Shop` may not call one `"coins"`.
- Do not touch the legacy Orb Rush code; the migration is the cutover (Plan 7).

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **The same receipt delivered twice** (Roblox retries, or a rejoin) → the second delivery grants nothing
   but still reports success, so a player is never paid twice and never charged for nothing (Task 2).
2. **A purchase that cannot be afforded, or an upgrade already at its maximum** → refused with a reason,
   and the balance is untouched (Task 1).
3. **A price that would go non-integer or negative** → refused by the pure catalogue, so a shop can never
   sell at a broken price (Task 1).
4. **An unknown product or asset id arriving from Roblox** → not granted, not recorded, and reported
   instead of silently swallowed (Task 2).
5. **A funnel with a duplicate or empty step** → rejected by the pure normaliser, so the analytics we read
   back can be trusted (Task 3).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Shop/shared/{init,Offers}.lua` | Descriptor; pure upgrade catalogue (levels, costs, effects). |
| `src/framework/capabilities/Shop/server/init.lua` | Server-authoritative purchase: validate, spend, record the level. |
| `src/framework/capabilities/Monetization/shared/{init,Catalog,Receipts}.lua` | Descriptor; pure pass/product catalogue; pure once-only rule. |
| `src/framework/capabilities/Monetization/server/init.lua` | `ProcessReceipt`, pass ownership, prompts, policy gate. |
| `src/framework/capabilities/Analytics/shared/{init,Funnel}.lua` | Descriptor; pure funnel normalisation. |
| `src/framework/capabilities/Analytics/server/init.lua` | Economy events and funnel steps. |
| `tests/capabilities/{ShopOffers,MonetizationCatalog,MonetizationReceipts,AnalyticsFunnel}.spec.luau` | Pure coverage. |
| `tests/scripts/monetization-composes.spec.sh` | Generates a game composing the three and builds it. |
| `scripts/verify.sh`, `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Gate and index. |

---

### Task 1: `capabilities/Shop` (coin sink, pure catalogue + server)

**Files:** create `Shop/shared/{init,Offers}.lua`, `Shop/server/init.lua`; test
`tests/capabilities/ShopOffers.spec.luau`.

**Interfaces:**
- `Offers.normalise(config: any): Catalog` where
  `Offer = { Id: string, Name: string, Effect: string, PerLevel: number, BaseCost: number, Growth: number, MaxLevel: number }`
  and `Catalog = { [string]: Offer }`;
  `Offers.cost(offer: Offer, level: number): number`; `Offers.next(offer: Offer, level: number): { level: number, cost: number }?`;
  `Offers.effect(offer: Offer, level: number): number`; `Offers.levelKey(offer: Offer): string` (returns `upgrade_<Id>`).
- The part `{ Id = "Shop", Depends = { "Economy", "Persistence" }, Init }` with `Init` returning
  `{ offers: Catalog, level: (player, id) -> number, purchase: (player, id) -> (boolean, string?), purchased: Signal }`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/ShopOffers.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/ShopOffers.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Offers = require("../../src/framework/capabilities/Shop/shared/Offers")

local catalog = Offers.normalise(nil)
Assert.notNil(catalog.Speed, "the default catalogue offers speed")
Assert.equal(catalog.Speed.Id, "Speed", "an offer keeps its id")
Assert.equal(catalog.Speed.MaxLevel, 5, "with a default maximum level")

local speed = catalog.Speed
Assert.equal(Offers.cost(speed, 0), speed.BaseCost, "the first level costs the base price")
Assert.isTrue(Offers.cost(speed, 1) > Offers.cost(speed, 0), "each level costs more")
Assert.equal(Offers.cost(speed, 1) % 1, 0, "a price is always a whole number")

local next_ = Offers.next(speed, 0)
Assert.equal(next_.level, 1, "the next level is one up")
Assert.equal(next_.cost, Offers.cost(speed, 0), "at the current level's price")
Assert.equal(Offers.next(speed, speed.MaxLevel), nil, "a maxed offer has no next level")

Assert.equal(Offers.effect(speed, 0), 0, "level zero has no effect")
Assert.equal(Offers.effect(speed, 2), speed.PerLevel * 2, "the effect scales with the level")
Assert.equal(Offers.levelKey(speed), "upgrade_Speed", "the level counter has a stable key")

-- A game can define its own offers, and a broken one is refused.
local custom = Offers.normalise({
    Shop = {
        Offers = {
            { Id = "Magnet", Effect = "Magnet", PerLevel = 4, BaseCost = 100, Growth = 1.5, MaxLevel = 3 },
        },
    },
})
Assert.equal(custom.Magnet.BaseCost, 100, "a configured offer wins")
Assert.equal(Offers.cost(custom.Magnet, 2), 225, "the growth applies per level")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Offers.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Shop = { Offers = { { Id = "Bad", BaseCost = -1 } } } }), "a negative price is refused")
Assert.isTrue(rejects({ Shop = { Offers = { { Id = "Bad", MaxLevel = 0 } } } }), "a zero max level is refused")
Assert.isTrue(rejects({ Shop = { Offers = { { Id = "coins" } } } }), "an offer may not take the balance's name")
Assert.isTrue(
    rejects({ Shop = { Offers = { { Id = "A" }, { Id = "A" } } } }),
    "two offers cannot share an id"
)

print("Shop/Offers tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `Shop/shared/init.lua`:

```lua
--!strict
-- Shop's descriptor: identity and composition facts for every realm.

return {
    Id = "Shop",
    Depends = { "Economy", "Persistence" },
    Priority = 0,
}
```

Create `Shop/shared/Offers.lua`:

```lua
--!strict
-- Pure upgrade catalogue: what a game can sell for its own coins, what each level
-- costs and what it is worth. No Roblox API, no state, so a broken price cannot
-- reach a player.

local Offers = {}

export type Offer = {
    Id: string,
    Name: string,
    Effect: string,
    PerLevel: number,
    BaseCost: number,
    Growth: number,
    MaxLevel: number,
}

export type Catalog = { [string]: Offer }

local RESERVED = "coins"

local DEFAULTS: { Offer } = {
    {
        Id = "Speed",
        Name = "Speed",
        Effect = "Speed",
        PerLevel = 2,
        BaseCost = 150,
        Growth = 1.6,
        MaxLevel = 5,
    },
    {
        Id = "Magnet",
        Name = "Magnet",
        Effect = "Magnet",
        PerLevel = 4,
        BaseCost = 200,
        Growth = 1.7,
        MaxLevel = 5,
    },
}

local function whole(value: any, fallback: number, label: string, minimum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

local function positive(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value <= 0 then
        error(`{label} must be a positive number`, 3)
    end
    return value
end

local function build(configured: any): Offer
    if type(configured) ~= "table" then
        error("an offer must be a table", 3)
    end
    local id = configured.Id
    if type(id) ~= "string" or id == "" then
        error("an offer needs an id", 3)
    end
    if id == RESERVED then
        error(`an offer may not be called "{RESERVED}"`, 3)
    end
    local name = configured.Name
    if name ~= nil and type(name) ~= "string" then
        error(`offer {id}: Name must be a string`, 3)
    end
    local effect = configured.Effect
    if effect ~= nil and type(effect) ~= "string" then
        error(`offer {id}: Effect must be a string`, 3)
    end
    return {
        Id = id,
        Name = if type(name) == "string" then name else id,
        Effect = if type(effect) == "string" then effect else id,
        PerLevel = positive(configured.PerLevel, 2, `offer {id}: PerLevel`),
        BaseCost = whole(configured.BaseCost, 100, `offer {id}: BaseCost`, 1),
        Growth = positive(configured.Growth, 1.6, `offer {id}: Growth`),
        MaxLevel = whole(configured.MaxLevel, 5, `offer {id}: MaxLevel`, 1),
    }
end

function Offers.normalise(config: any): Catalog
    local configured = if type(config) == "table" then config.Shop else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Shop must be a table", 2)
    end
    configured = configured or {}

    local list = configured.Offers
    if list == nil then
        list = DEFAULTS
    elseif type(list) ~= "table" then
        error("Shop.Offers must be a list", 2)
    end

    local catalog: Catalog = {}
    for _, entry in ipairs(list) do
        local offer = build(entry)
        if catalog[offer.Id] ~= nil then
            error(`two offers share the id {offer.Id}`, 2)
        end
        catalog[offer.Id] = offer
    end
    return catalog
end

-- base price times the growth, once per level already owned, always whole.
function Offers.cost(offer: Offer, level: number): number
    local owned = whole(level, 0, "the level", 0)
    return math.floor(offer.BaseCost * offer.Growth ^ owned + 0.5)
end

function Offers.next(offer: Offer, level: number): { level: number, cost: number }?
    local owned = whole(level, 0, "the level", 0)
    if owned >= offer.MaxLevel then
        return nil
    end
    return { level = owned + 1, cost = Offers.cost(offer, owned) }
end

function Offers.effect(offer: Offer, level: number): number
    return offer.PerLevel * whole(level, 0, "the level", 0)
end

function Offers.levelKey(offer: Offer): string
    return `upgrade_{offer.Id}`
end

return Offers
```

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Write the server part** — create `Shop/server/init.lua`:

```lua
--!strict
-- Shop (server): a purchase is validated here and nowhere else. The client may ask,
-- but only this decides whether a player can afford an upgrade.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Offers = require(ReplicatedStorage.Framework.Capabilities.Shop.Offers)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Shop = { Id = "Shop" }

function Shop.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local catalog = Offers.normalise(ctx.Config)
    local purchased = Signal.new()

    local function levelOf(player: Player, offer: Offers.Offer): number
        return persistence.get(player).stats[Offers.levelKey(offer)] or 0
    end

    return {
        offers = catalog,
        purchased = purchased,
        level = function(player: Player, id: string): number
            local offer = catalog[id]
            if not offer then
                return 0
            end
            return levelOf(player, offer)
        end,
        next = function(player: Player, id: string): { level: number, cost: number }?
            local offer = catalog[id]
            if not offer then
                return nil
            end
            return Offers.next(offer, levelOf(player, offer))
        end,
        purchase = function(player: Player, id: string): (boolean, string?)
            local offer = catalog[id]
            if not offer then
                return false, "unknown offer"
            end

            local step = Offers.next(offer, levelOf(player, offer))
            if not step then
                return false, "already at the maximum level"
            end

            local balance = economy.get(player)
            if balance < step.cost then
                return false, "not enough coins"
            end

            -- Server order: take the coins first, then record the level, so a
            -- failure on the second step can never hand out a free upgrade.
            economy.add(player, -step.cost, `shop_{offer.Id}`)
            persistence.setCounter(player, Offers.levelKey(offer), step.level)
            purchased:fire(player, offer.Id, step.level)
            return true, nil
        end,
    }
end

return Shop
```

- [ ] **Step 6: Run the gate** (read its **exit code**) and commit —
  `git add src/framework/capabilities/Shop tests/capabilities/ShopOffers.spec.luau && git commit -m "feat(shop): add the coin shop with server-validated purchases"`

---

### Task 2: `capabilities/Monetization` (Robux, exactly once)

**Files:** create `Monetization/shared/{init,Catalog,Receipts}.lua`, `Monetization/server/init.lua`;
tests `tests/capabilities/MonetizationCatalog.spec.luau`, `tests/capabilities/MonetizationReceipts.spec.luau`.

**Interfaces:**
- `Catalog.normalise(config: any): { Passes: { [string]: Pass }, Products: { [string]: Product } }` where
  `Pass = { Id: string, Name: string, AssetId: number }` and
  `Product = { Id: string, Name: string, AssetId: number, Coins: number }`;
  `Catalog.passByAsset(catalog, assetId): Pass?`; `Catalog.productByAsset(catalog, assetId): Product?`.
- `Receipts.keyFor(purchaseId: string): string`; `Receipts.resolve(product: Product, purchaseId: string, profile: Schema.Profile): { grant: boolean, coins: number, key: string }`.
- The part `{ Id = "Monetization", Depends = { "Persistence", "Economy" }, Init }` with `Init` returning
  `{ catalog, grantReceipt, ownsPass, promptPass, promptProduct, policy }`.

- [ ] **Step 1: Write the failing tests.**

Create `tests/capabilities/MonetizationCatalog.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/MonetizationCatalog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Catalog = require("../../src/framework/capabilities/Monetization/shared/Catalog")

-- A game with nothing to sell still composes cleanly.
local empty = Catalog.normalise(nil)
Assert.equal(empty.Passes.DoubleCoins, nil, "there is no default game pass")
Assert.equal(empty.Products.Coins100, nil, "and no default product")

local catalog = Catalog.normalise({
    Monetization = {
        Passes = { { Id = "Vip", Name = "VIP", AssetId = 111 } },
        Products = { { Id = "Coins100", Name = "100 coins", AssetId = 222, Coins = 100 } },
    },
})
Assert.equal(catalog.Passes.Vip.AssetId, 111, "a pass keeps its asset id")
Assert.equal(catalog.Products.Coins100.Coins, 100, "a product knows what it grants")
Assert.equal(Catalog.passByAsset(catalog, 111).Id, "Vip", "a pass is found by asset id")
Assert.equal(Catalog.productByAsset(catalog, 222).Id, "Coins100", "a product is found by asset id")
Assert.equal(Catalog.productByAsset(catalog, 999), nil, "an unknown asset id matches nothing")
Assert.equal(Catalog.passByAsset(catalog, 222), nil, "an asset id does not leak across kinds")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Catalog.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Monetization = { Products = { { Id = "A", AssetId = 1, Coins = -1 } } } }), "a negative grant is refused")
Assert.isTrue(rejects({ Monetization = { Products = { { Id = "A", AssetId = 0, Coins = 1 } } } }), "a zero asset id is refused")
Assert.isTrue(
    rejects({
        Monetization = {
            Passes = { { Id = "A", AssetId = 5 } },
            Products = { { Id = "B", AssetId = 5, Coins = 1 } },
        },
    }),
    "two things cannot share an asset id"
)

print("Monetization/Catalog tests passed")
```

Create `tests/capabilities/MonetizationReceipts.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/MonetizationReceipts.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Receipts = require("../../src/framework/capabilities/Monetization/shared/Receipts")
local Schema = require("../../src/framework/capabilities/Persistence/shared/Schema")

local product = { Id = "Coins100", Name = "100 coins", AssetId = 222, Coins = 100 }

-- A fresh receipt grants once.
local first = Receipts.resolve(product, "purchase-1", Schema.empty())
Assert.isTrue(first.grant, "a fresh receipt grants")
Assert.equal(first.coins, 100, "and pays the product's coins")
Assert.equal(first.key, "receipt_purchase-1", "with a stable key to record")

-- The same receipt delivered again grants nothing, and is not an error.
local profile = Schema.empty()
profile.rewards[first.key] = true
local second = Receipts.resolve(product, "purchase-1", profile)
Assert.isTrue(not second.grant, "a replayed receipt does not pay twice")
Assert.equal(second.coins, 0, "and pays nothing")

-- A different purchase of the same product is a new grant.
Assert.isTrue(Receipts.resolve(product, "purchase-2", profile).grant, "another purchase is new")

-- A product that grants nothing still records its receipt, so it is never paid twice.
local cosmetic = { Id = "Skin", Name = "Skin", AssetId = 333, Coins = 0 }
local cosmeticReceipt = Receipts.resolve(cosmetic, "purchase-3", Schema.empty())
Assert.isTrue(cosmeticReceipt.grant, "a cosmetic purchase is still a grant")
Assert.equal(cosmeticReceipt.coins, 0, "that pays no coins")

local function rejects(purchaseId: any): boolean
    local ok = pcall(function()
        Receipts.resolve(product, purchaseId, Schema.empty())
    end)
    return not ok
end

Assert.isTrue(rejects(""), "an empty purchase id is refused")
Assert.isTrue(rejects(nil), "a missing purchase id is refused")

print("Monetization/Receipts tests passed")
```

- [ ] **Step 2: Run them and verify they fail.**
- [ ] **Step 3: Implement** the three shared files:

```lua
-- Monetization/shared/init.lua
--!strict
return { Id = "Monetization", Depends = { "Persistence", "Economy" }, Priority = 20 }
```

```lua
-- Monetization/shared/Catalog.lua
--!strict
-- Pure catalogue of what a game sells for Robux. Asset ids are data, never logic,
-- and a game with nothing to sell composes cleanly.

local Catalog = {}

export type Pass = { Id: string, Name: string, AssetId: number }
export type Product = { Id: string, Name: string, AssetId: number, Coins: number }
export type Catalog = { Passes: { [string]: Pass }, Products: { [string]: Product } }

local function assetId(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value <= 0 then
        error(`{label} needs a positive whole AssetId`, 3)
    end
    return value
end

local function nameOf(entry: any, id: string): string
    if entry.Name == nil then
        return id
    end
    if type(entry.Name) ~= "string" or entry.Name == "" then
        error(`{id}: Name must be a non-empty string`, 3)
    end
    return entry.Name
end

local function idOf(entry: any): string
    if type(entry) ~= "table" then
        error("a catalogue entry must be a table", 3)
    end
    if type(entry.Id) ~= "string" or entry.Id == "" then
        error("a catalogue entry needs an id", 3)
    end
    return entry.Id
end

function Catalog.normalise(config: any): Catalog
    local configured = if type(config) == "table" then config.Monetization else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Monetization must be a table", 2)
    end
    configured = configured or {}

    local catalog: Catalog = { Passes = {}, Products = {} }
    local usedAssets: { [number]: string } = {}

    local passes = configured.Passes
    if passes ~= nil then
        if type(passes) ~= "table" then
            error("Monetization.Passes must be a list", 2)
        end
        for _, entry in ipairs(passes) do
            local id = idOf(entry)
            local asset = assetId(entry.AssetId, `pass {id}`)
            if usedAssets[asset] then
                error(`asset {asset} is used by both {usedAssets[asset]} and {id}`, 2)
            end
            usedAssets[asset] = id
            catalog.Passes[id] = { Id = id, Name = nameOf(entry, id), AssetId = asset }
        end
    end

    local products = configured.Products
    if products ~= nil then
        if type(products) ~= "table" then
            error("Monetization.Products must be a list", 2)
        end
        for _, entry in ipairs(products) do
            local id = idOf(entry)
            local asset = assetId(entry.AssetId, `product {id}`)
            if usedAssets[asset] then
                error(`asset {asset} is used by both {usedAssets[asset]} and {id}`, 2)
            end
            usedAssets[asset] = id
            local coins = entry.Coins
            if coins == nil then
                coins = 0
            elseif type(coins) ~= "number" or coins ~= coins or coins % 1 ~= 0 or coins < 0 then
                error(`product {id}: Coins must be a whole, non-negative number`, 2)
            end
            catalog.Products[id] = { Id = id, Name = nameOf(entry, id), AssetId = asset, Coins = coins }
        end
    end

    return catalog
end

function Catalog.passByAsset(catalog: Catalog, assetId_: number): Pass?
    for _, pass in pairs(catalog.Passes) do
        if pass.AssetId == assetId_ then
            return pass
        end
    end
    return nil
end

function Catalog.productByAsset(catalog: Catalog, assetId_: number): Product?
    for _, product in pairs(catalog.Products) do
        if product.AssetId == assetId_ then
            return product
        end
    end
    return nil
end

return Catalog
```

```lua
-- Monetization/shared/Receipts.lua
--!strict
-- Pure once-only rule for Roblox receipts. A PurchaseId is granted exactly once,
-- ever: the decision lives here so it is the thing under test, not the wiring.

local Receipts = {}

export type Decision = {
    grant: boolean,
    coins: number,
    key: string,
}

local function keyFor(purchaseId: any): string
    if type(purchaseId) ~= "string" or purchaseId == "" then
        error("a receipt needs a purchase id", 2)
    end
    return `receipt_{purchaseId}`
end

Receipts.keyFor = keyFor

-- `profile` is only read: the caller records the key once the grant is persisted,
-- so a crash between the two can only replay an ungranted receipt, never a paid one.
function Receipts.resolve(product: any, purchaseId: any, profile: any): Decision
    local key = keyFor(purchaseId)
    if type(product) ~= "table" or type(product.Coins) ~= "number" then
        error("a receipt needs to know what it grants", 2)
    end
    if type(profile) ~= "table" or type(profile.rewards) ~= "table" then
        error("a receipt needs the player's profile", 2)
    end

    if profile.rewards[key] == true then
        return { grant = false, coins = 0, key = key }
    end
    return { grant = true, coins = product.Coins, key = key }
end

return Receipts
```

- [ ] **Step 4: Run the tests** — both PASS.
- [ ] **Step 5: Write the server part** — create `Monetization/server/init.lua`:

```lua
--!strict
-- Monetization (server): the Robux side. Every receipt is decided by the pure rule
-- and recorded before it is confirmed, so a retry can never pay twice. Nothing is
-- granted for an asset id the game did not declare.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capabilities.Monetization.Catalog)
local Receipts = require(ReplicatedStorage.Framework.Capabilities.Monetization.Receipts)

local Monetization = { Id = "Monetization" }

function Monetization.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local log = ctx.Logger
    local catalog = Catalog.normalise(ctx.Config)

    local passCache: { [Player]: { [number]: boolean } } = {}

    local function ownsPass(player: Player, passId: string): boolean
        local pass = catalog.Passes[passId]
        if not pass then
            return false
        end
        local cached = passCache[player]
        if cached and cached[pass.AssetId] ~= nil then
            return cached[pass.AssetId]
        end
        local ok, owns = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.AssetId)
        end)
        if not ok then
            return false
        end
        passCache[player] = cached or {}
        passCache[player][pass.AssetId] = owns
        return owns
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        passCache[player] = nil
    end)

    -- Roblox retries this until it is answered with Granted or NotProcessedYet.
    MarketplaceService.ProcessReceipt = function(receiptInfo: any): Enum.ProductPurchaseDecision
        local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
        if not player then
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        local product = Catalog.productByAsset(catalog, receiptInfo.ProductId)
        if not product then
            log:error(`a receipt arrived for asset {receiptInfo.ProductId}, which the game does not sell`)
            return Enum.ProductPurchaseDecision.NotProcessedYet
        end

        local decision = Receipts.resolve(product, receiptInfo.PurchaseId, persistence.get(player))
        if not decision.grant then
            -- Already paid: confirm it so Roblox stops retrying.
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end

        if decision.coins > 0 then
            economy.add(player, decision.coins, product.Id)
        end
        persistence.markReward(player, decision.key)
        persistence.save(player)

        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    return {
        catalog = catalog,
        ownsPass = ownsPass,
        promptPass = function(player: Player, passId: string)
            local pass = catalog.Passes[passId]
            if pass then
                MarketplaceService:PromptGamePassPurchase(player, pass.AssetId)
            end
        end,
        promptProduct = function(player: Player, productId: string)
            local product = catalog.Products[productId]
            if product then
                MarketplaceService:PromptProductPurchase(player, product.AssetId)
            end
        end,
        policy = function(player: Player): any
            local ok, info = pcall(function()
                return PolicyService:GetPolicyInfoForPlayerAsync(player)
            end)
            return if ok then info else nil
        end,
    }
end

return Monetization
```

- [ ] **Step 6: Run the gate and commit** —
  `git add src/framework/capabilities/Monetization tests/capabilities/Monetization*.spec.luau && git commit -m "feat(monetization): sell passes and products, paying each receipt exactly once"`

---

### Task 3: `capabilities/Analytics` (economy events and funnels)

**Files:** create `Analytics/shared/{init,Funnel}.lua`, `Analytics/server/init.lua`; test
`tests/capabilities/AnalyticsFunnel.spec.luau`.

**Interfaces:** `Funnel.normalise(steps: any): { string }` (ordered, unique, non-empty);
`Funnel.index(steps: { string }, name: string): number?`. The part
`{ Id = "Analytics", Depends = {}, Init }` with `Init` returning
`{ logEconomy: (player, flow, amount, balance, kind) -> (), logStep: (player, step) -> () }`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/AnalyticsFunnel.spec.luau`:

```lua
--!strict
-- Run headless: luau tests/capabilities/AnalyticsFunnel.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Funnel = require("../../src/framework/capabilities/Analytics/shared/Funnel")

local steps = Funnel.normalise(nil)
Assert.equal(steps[1], "join", "the default funnel starts at join")
Assert.equal(#steps, 4, "and has its default steps")

local custom = Funnel.normalise({ Analytics = { Funnel = { "join", "shop", "purchase" } } })
Assert.equal(#custom, 3, "a configured funnel is used as given")
Assert.equal(Funnel.index(custom, "shop"), 2, "a step knows its position")
Assert.equal(Funnel.index(custom, "nope"), nil, "an unknown step has no position")

local function rejects(value: any): boolean
    local ok = pcall(function()
        Funnel.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Analytics = { Funnel = { "join", "join" } } }), "a duplicate step is refused")
Assert.isTrue(rejects({ Analytics = { Funnel = { "" } } }), "an empty step is refused")
Assert.isTrue(rejects({ Analytics = { Funnel = "join" } }), "a non-list funnel is refused")

print("Analytics/Funnel tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement** the two shared files:

```lua
-- Analytics/shared/init.lua
--!strict
return { Id = "Analytics", Depends = {}, Priority = 0 }
```

```lua
-- Analytics/shared/Funnel.lua
--!strict
-- Pure funnel definition: the ordered steps a player is expected to walk, so the
-- numbers we read back later are the ones we meant to measure.

local Funnel = {}

local DEFAULTS: { string } = { "join", "first_collectable", "shop", "purchase" }

function Funnel.normalise(config: any): { string }
    local configured = if type(config) == "table" then config.Analytics else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Analytics must be a table", 2)
    end
    configured = configured or {}

    local steps = configured.Funnel
    if steps == nil then
        return table.clone(DEFAULTS)
    end
    if type(steps) ~= "table" then
        error("Analytics.Funnel must be a list of steps", 2)
    end

    local seen: { [string]: boolean } = {}
    local result: { string } = {}
    for index, step in ipairs(steps) do
        if type(step) ~= "string" or step == "" then
            error(`step #{index} must be a non-empty name`, 2)
        end
        if seen[step] then
            error(`the funnel lists {step} twice`, 2)
        end
        seen[step] = true
        table.insert(result, step)
    end
    if #result == 0 then
        error("a funnel needs at least one step", 2)
    end
    return result
end

function Funnel.index(steps: { string }, name: string): number?
    for index, step in ipairs(steps) do
        if step == name then
            return index
        end
    end
    return nil
end

return Funnel
```

- [ ] **Step 4: Run the test, then write the server part** — create `Analytics/server/init.lua`:

```lua
--!strict
-- Analytics (server): the numbers the game is judged by. It only reports; it never
-- decides anything, and it never throws into the game if Roblox's service refuses.

local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Funnel = require(ReplicatedStorage.Framework.Capabilities.Analytics.Funnel)

local Analytics = { Id = "Analytics" }

function Analytics.Init(ctx: any): any
    local catalog = ctx.Config
    local settings = if type(catalog) == "table" and type(catalog.Analytics) == "table" then catalog.Analytics else {}
    local funnelName = if type(settings.Name) == "string" then settings.Name else "Main"
    local steps = Funnel.normalise(catalog)
    local seen: { [Player]: { [string]: boolean } } = {}

    local function logEconomy(player: Player, flow: Enum.AnalyticsEconomyFlowType, amount: number, balance: number, kind: string)
        pcall(function()
            AnalyticsService:LogEconomyEvent(player, flow, "Coins", amount, balance, kind, "")
        end)
    end

    return {
        steps = steps,
        logEconomy = logEconomy,
        -- A step is reported once per player, in the order the funnel defines.
        logStep = function(player: Player, step: string)
            if Funnel.index(steps, step) == nil then
                return
            end
            local reported = seen[player]
            if not reported then
                reported = {}
                seen[player] = reported
            end
            if reported[step] then
                return
            end
            reported[step] = true
            pcall(function()
                AnalyticsService:LogFunnelStepEvent(player, funnelName, step)
            end)
        end,
    }
end

return Analytics
```

- [ ] **Step 5: Run the gate and commit** —
  `git add src/framework/capabilities/Analytics tests/capabilities/AnalyticsFunnel.spec.luau && git commit -m "feat(analytics): report economy events and funnel steps"`

---

### Task 4: Compose, index and changelog

**Files:** create `tests/scripts/monetization-composes.spec.sh`; modify `scripts/verify.sh`, `MODULES.md`,
`docs/plans/README.md`, `CHANGELOG.md`.

- [ ] **Step 1:** create `tests/scripts/monetization-composes.spec.sh` by copying
  `tests/scripts/data-composes.spec.sh`, changing `NAME="ZzMonetizationGame"`, `SLUG="zz-monetization-game"`
  and generating with `scripts/new-game.sh "$NAME" Shop Monetization Analytics` (same per-realm and
  `rojo build` checks).
- [ ] **Step 2:** add the three new `shared` trees to the `luau-analyze` step in `scripts/verify.sh`.
- [ ] **Step 3:** list the three capabilities in `MODULES.md`, mark Plan 6 done in `docs/plans/README.md`
  with execution notes, and add the changelog bullet.
- [ ] **Step 4:** `./scripts/verify.sh` (check the **exit code**), then
  `git add -A && git commit -m "docs: list the shop, monetization and analytics capabilities and close plan 6"`.

---

## Self-Review

**Spec coverage:** §8 monetization (passes, products, idempotent `ProcessReceipt`, policy gate), §6 catalog
(`Shop`, `Monetization`, `Analytics`), hard rule 10 (zero cost: only free Roblox services; no paid asset
upload), §9 testing (every model pure and headless; the composed build proves the wiring maps). The
storefront (icon, thumbnails, description) stays in Plan 8, and the Orb Rush cutover in Plan 7.

**Placeholder scan:** no TBD/TODO; every code step carries the actual code.

**Type consistency:** `Offers.Offer`/`Catalog` are consumed by `Shop/server`; `Catalog.Catalog` and
`Receipts.Decision` by `Monetization/server`; `Funnel` by `Analytics/server`. All three parts return
`{ Id, Init }` and use `ctx.get(...)` for their dependencies, never another capability's internals.
Upgrade levels reuse Plan 5's counter namespace (`stats["upgrade_<Id>"]`) and receipts reuse its
`rewards` map, so no schema migration is needed.

**Review Focus:** a replayed receipt (Task 2), an unaffordable or maxed purchase (Task 1), a broken price
(Task 1), an unknown asset id (Task 2), a duplicate funnel step (Task 3).
