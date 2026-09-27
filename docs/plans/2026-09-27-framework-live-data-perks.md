# Roblox GameFramework — Live Data & Pass Perks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the revenue path real. `Analytics` stops being inert (it reports the funnel and the economy itself, from whatever is composed, with no game wiring), and a Robux **game pass finally grants something**: a pass can carry a passive effect, and `Economy` applies it — so ×2 coins is a thing you can sell.

**Architecture:** `Analytics` already normalises a funnel; it gains a pure resolver for the step names each signal maps to, and its server subscribes **lazily** to the capabilities that are composed (`Persistence`, `Economy`, `Collectables`, `Shop`), skipping the ones that are not. `Monetization`'s catalogue gives a pass an optional `Effect` and `Value`; its server exposes `effectValue(player, effect)`, and `Economy` consults it lazily on a positive grant. Both lookups are optional and reported, exactly like `Collectables`→`Worldgen`.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, the framework from Plans 1–9.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§8 monetization, §6 `Analytics`/`Monetization`/`Economy`, §5.1 isolation)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees stay pure and pass `luau-analyze`; a pure module never `require`s another (inject).
- A capability reaches another only through `ctx.get` (its public API) or not at all; an optional
  collaborator is looked up **lazily** with a clear error only where it is genuinely required.
- **Zero cost:** only free Roblox services. A pass is data (`AssetId`, `Effect`, `Value`); a game with no
  passes composes and sells nothing, and says so once instead of quietly doing nothing.
- Server authority: a multiplier is applied on the server, from the server's own record of ownership.
- Numbers live in config; `Economy` keeps its invariant that a balance only moves by whole amounts.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A funnel step name that is not in the funnel** → refused while reading the config, so the analytics we
   read back are the ones we meant to measure (Task 1).
2. **A game with no `Analytics`, `Shop` or `Collectables` composed** → `Analytics` still boots and reports
   what it can, instead of failing on a nil (Task 1).
3. **A pass with a broken effect value** (`0`, negative, or an effect with no value) → refused by the
   catalogue, so a pass cannot be sold and then silently give nothing (Task 2).
4. **A multiplier applied to a spend** → the balance drops by the real cost, never by a multiplied one
   (Task 2).
5. **A player who owns no pass** → the multiplier is exactly 1, so the economy is unchanged for everyone
   else (Task 2).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Analytics/shared/{init,Funnel}.lua` | Descriptor; funnel + the step-name resolver. |
| `src/framework/capabilities/Analytics/server/init.lua` | Subscribes lazily and reports the funnel and the economy. |
| `src/framework/capabilities/Monetization/shared/Catalog.lua` | A pass gains an optional effect and value. |
| `src/framework/capabilities/Monetization/server/init.lua` | Exposes `effectValue(player, effect)`. |
| `src/framework/capabilities/Economy/shared/Ledger.lua` | `apply` gains an optional multiplier. |
| `src/framework/capabilities/Economy/server/init.lua` | Applies the pass multiplier on a grant, lazily. |
| `src/games/orb-rush/shared/Game.lua` | Turns the funnel on and declares the ×2 pass. |
| `tests/capabilities/{AnalyticsFunnel,MonetizationCatalog,EconomyLedger}.spec.luau` | Pure coverage. |

---

### Task 1: `Analytics` reports by itself

**Files:** modify `Analytics/shared/{init,Funnel}.lua`, `Analytics/server/init.lua`; test
`tests/capabilities/AnalyticsFunnel.spec.luau` (extend).

**Interfaces:** `Funnel.resolve(config: any): { Name: string, Funnel: { string }, Steps: { Join: string, FirstCollectable: string, Shop: string } }`
— every step name must be present in the funnel, or it throws.

- [ ] **Step 1: Extend the failing test** — append to `tests/capabilities/AnalyticsFunnel.spec.luau`:

```lua
-- The step names a signal maps to are resolved and validated against the funnel.
local resolved = Funnel.resolve(nil)
Assert.equal(resolved.Name, "Main", "a name has a default")
Assert.equal(resolved.Steps.Join, resolved.Funnel[1], "join is the funnel's first step by default")
Assert.equal(resolved.Steps.FirstCollectable, "first_collectable", "with a default step name")

local configured = Funnel.resolve({
    Analytics = {
        Name = "OrbRush",
        Funnel = { "start", "orb", "buy" },
        Steps = { Join = "start", FirstCollectable = "orb", Shop = "buy" },
    },
})
Assert.equal(configured.Name, "OrbRush", "the name is read")
Assert.equal(configured.Steps.Shop, "buy", "the step names are read")

-- A step that is not in the funnel would report a step nobody measures.
local function resolveRejects(value: any): boolean
    local ok = pcall(function()
        Funnel.resolve(value)
    end)
    return not ok
end

Assert.isTrue(
    resolveRejects({ Analytics = { Funnel = { "a", "b" }, Steps = { Shop = "nowhere" } } }),
    "a step outside the funnel is refused"
)

print("Analytics/Funnel tests passed")
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement** — add to `Analytics/shared/Funnel.lua`:

```lua
export type Resolved = {
    Name: string,
    Funnel: { string },
    Steps: { Join: string, FirstCollectable: string, Shop: string },
}

-- The step names each signal maps to. A name that is not in the funnel would report
-- a step nobody measures, so it is refused here.
function Funnel.resolve(config: any): Resolved
    local funnel = Funnel.normalise(config)
    local configured = if type(config) == "table" and type(config.Analytics) == "table" then config.Analytics else {}
    local name = if type(configured.Name) == "string" and configured.Name ~= "" then configured.Name else "Main"
    local given = if type(configured.Steps) == "table" then configured.Steps else {}

    local function step(key: string, fallback: string): string
        local value = given[key]
        if value == nil then
            value = fallback
        end
        if type(value) ~= "string" or Funnel.index(funnel, value) == nil then
            error(`Analytics.Steps.{key} must name a step of the funnel`, 2)
        end
        return value
    end

    return {
        Name = name,
        Funnel = funnel,
        Steps = {
            Join = step("Join", funnel[1]),
            FirstCollectable = step("FirstCollectable", "first_collectable"),
            Shop = step("Shop", "shop"),
        },
    }
end
```

  Careful: `FirstCollectable`/`Shop` default to names that may not be in a custom funnel — the default
  funnel is `{ "join", "first_collectable", "shop", "purchase" }`, so they are. For a custom funnel the game
  must pass `Steps`, which the error says.

- [ ] **Step 4: Run the test** — PASS.
- [ ] **Step 5: Rewrite the server** — `Analytics/server/init.lua` subscribes to whatever is composed:

```lua
function Analytics.Init(ctx: any): any
    local settings = Funnel.resolve(ctx.Config)
    local log = ctx.Logger
    local reported: { [Player]: { [string]: boolean } } = {}

    local function logStep(player: Player, step: string)
        local seen = reported[player]
        if not seen then
            seen = {}
            reported[player] = seen
        end
        if seen[step] then
            return
        end
        seen[step] = true
        pcall(function()
            AnalyticsService:LogFunnelSteps(player, { { step = step, funnel = settings.Name } })
        end)
    end

    local function logEconomy(player: Player, amount: number, balance: number)
        local flow = if amount < 0
            then Enum.AnalyticsEconomyFlowType.Sink
            else Enum.AnalyticsEconomyFlowType.Source
        pcall(function()
            AnalyticsService:LogEconomyEvent(
                player,
                flow,
                "Coins",
                math.abs(amount),
                balance,
                Enum.AnalyticsEconomyTransactionType.Gameplay,
                ""
            )
        end)
    end

    -- Whatever is composed reports; whatever is not simply does not. That keeps
    -- Analytics usable in any composition instead of demanding a fixed one.
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local collectables = ctx.get("Collectables")
    local shop = ctx.get("Shop")
    local players = ctx.get("Players")

    if persistence then
        persistence.loaded:connect(function(player: Player)
            logStep(player, settings.Steps.Join)
        end)
    end
    if economy then
        economy.changed:connect(function(player: Player, balance: number, amount: number)
            logEconomy(player, amount, balance)
        end)
    end
    if collectables then
        local first = true
        collectables.collected:connect(function(player: Player)
            if first then
                first = false
                logStep(player, settings.Steps.FirstCollectable)
            end
        end)
    end
    if shop then
        shop.purchased:connect(function(player: Player)
            logStep(player, settings.Steps.Shop)
        end)
    end
    if log then
        log:info(`analytics: funnel {settings.Name} with {#settings.Funnel} step(s)`)
    end

    return { settings = settings, logStep = logStep, logEconomy = logEconomy }
end
```

  Two details the implementer must keep: `reported` must be cleared on `PlayerRemoving` (use the `Players`
  service directly, as the other capabilities do), and the client never sees any of this.

- [ ] **Step 6: Run the gate, then commit** —
  `git add src/framework/capabilities/Analytics tests/capabilities/AnalyticsFunnel.spec.luau && git commit -m "feat(analytics): report the funnel and the economy by itself"`

---

### Task 2: A pass grants a passive effect

**Files:** modify `Monetization/shared/{Catalog,init}.lua`'s server, `Economy/shared/Ledger.lua`,
`Economy/server/init.lua`; tests `tests/capabilities/MonetizationCatalog.spec.luau` (extend),
`tests/capabilities/EconomyLedger.spec.luau` (extend).

**Interfaces:**
- `Pass = { Id, Name, AssetId, Effect: string?, Value: number? }`.
- `Monetization`'s `Init` returns, in addition, `effectValue(player, effect) -> number` (the highest `Value`
  among the owned passes carrying that effect; `1` when none).
- `Ledger.apply(balance, delta, multiplier: number?)`: a **positive** delta is multiplied and rounded to a
  whole number; a spend is not.

- [ ] **Step 1: Extend the failing tests.**

Add to `tests/capabilities/MonetizationCatalog.spec.luau`:

```lua
-- A pass can carry a passive effect; a broken one is refused.
local withEffect = Catalog.normalise({
    Monetization = {
        Passes = { { Id = "Double", AssetId = 111, Effect = "Coins", Value = 2 } },
    },
})
Assert.equal(withEffect.Passes.Double.Effect, "Coins", "a pass keeps its effect")
Assert.equal(withEffect.Passes.Double.Value, 2, "and its value")
Assert.equal(catalog.Passes.Vip.Effect, nil, "a pass without an effect has none")

Assert.isTrue(
    rejects({ Monetization = { Passes = { { Id = "Bad", AssetId = 1, Effect = "Coins", Value = 0 } } } }),
    "an effect must be worth at least one"
)
Assert.isTrue(
    rejects({ Monetization = { Passes = { { Id = "Bad", AssetId = 1, Effect = "Coins", Value = -2 } } } }),
    "a negative effect is refused"
)
Assert.isTrue(
    rejects({ Monetization = { Passes = { { Id = "Bad", AssetId = 1, Value = 2 } } } }),
    "a value without an effect is refused"
)
```

Add to `tests/capabilities/EconomyLedger.spec.luau`:

```lua
-- A multiplier only ever helps a grant, never a spend, and stays whole.
Assert.equal(Ledger.apply(10, 5, 2), 20, "a grant is multiplied")
Assert.equal(Ledger.apply(10, -5, 2), 5, "a spend is not multiplied")
Assert.equal(Ledger.apply(10, 3, 1), 13, "a multiplier of one changes nothing")
Assert.equal(Ledger.apply(10, 3, 1.5), 15, "a fractional multiplier rounds to a whole amount")
Assert.equal(Ledger.apply(10, 0, 5), 10, "a zero grant stays zero")

local function rejectsMultiplier(value: any): boolean
    local ok = pcall(function()
        Ledger.apply(0, 10, value)
    end)
    return not ok
end

Assert.isTrue(rejectsMultiplier(0.5), "a multiplier below one is refused")
Assert.isTrue(rejectsMultiplier(-1), "a negative multiplier is refused")
```

- [ ] **Step 2: Run them and verify they fail.**
- [ ] **Step 3: Implement.** In `Catalog.lua`'s `Pass` type and pass loop, accept `Effect`/`Value` and refuse
  a broken pair:

```lua
            local effect = entry.Effect
            if effect ~= nil and (type(effect) ~= "string" or effect == "") then
                error(`pass {id}: Effect must be a non-empty string`, 2)
            end
            local value = entry.Value
            if effect == nil and value ~= nil then
                error(`pass {id}: Value needs an Effect`, 2)
            end
            if effect ~= nil then
                if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < 1 then
                    error(`pass {id}: Value must be a whole number of at least 1`, 2)
                end
            end
            catalog.Passes[id] = {
                Id = id,
                Name = nameOf(entry, id),
                AssetId = asset,
                Effect = effect,
                Value = value,
            }
```

  In `Ledger.lua`:

```lua
-- `multiplier` only applies to a grant: a spend must cost exactly what it says.
function Ledger.apply(balance: number, delta: number, multiplier: number?): number
    local rate = if multiplier == nil then 1 else multiplier
    if type(rate) ~= "number" or rate ~= rate or rate < 1 then
        error("the multiplier must be a number of at least 1", 3)
    end
    local change = whole(delta, "the amount")
    if change > 0 then
        change = math.floor(change * rate + 0.5)
    end
    return Ledger.apply(balance, change)
end
```

  In `Economy/server/init.lua`:

```lua
    local function multiplierFor(player: Player): number
        local monetization = ctx.get("Monetization")
        if not monetization then
            return 1
        end
        return monetization.effectValue(player, "Coins") or 1
    end

        add = function(player: Player, amount: number, reason: string?): number
            local balance = Ledger.apply(persistence.get(player).coins, amount, multiplierFor(player))
            ...
```

  In `Monetization/server/init.lua`, expose it:

```lua
        effectValue = function(player: Player, effect: string): number
            local best = 1
            for _, pass in pairs(catalog.Passes) do
                if pass.Effect == effect and ownsPass(player, pass.Id) then
                    best = math.max(best, pass.Value or 1)
                end
            end
            return best
        end,
```

- [ ] **Step 4: Run the tests and the gate.**
- [ ] **Step 5: Commit** —
  `git add src/framework/capabilities/Monetization src/framework/capabilities/Economy tests/capabilities/MonetizationCatalog.spec.luau tests/capabilities/EconomyLedger.spec.luau && git commit -m "feat(monetization): let a game pass grant a passive effect"`

---

### Task 3: Orb Rush sells something, and says when it cannot

**Files:** modify `src/games/orb-rush/shared/Game.lua`, `Monetization/server/init.lua`,
`docs/guides/how-to-publish.md`, `MODULES.md`, `CHANGELOG.md`, `docs/plans/README.md`.

- [ ] **Step 1: Turn the game's analytics on** — in `Game.lua`:

```lua
        Analytics = {
            Name = "OrbRush",
            Funnel = { "join", "first_collectable", "shop" },
            Steps = { Join = "join", FirstCollectable = "first_collectable", Shop = "shop" },
        },
```

- [ ] **Step 2: Say when the game sells nothing** — in `Monetization/server/init.lua`'s `Init`, once:

```lua
    local offers = 0
    for _ in pairs(catalog.Passes) do
        offers += 1
    end
    for _ in pairs(catalog.Products) do
        offers += 1
    end
    if offers == 0 then
        log:warn("Monetization: this game declares no passes or products, so it earns nothing yet")
    else
        log:info(`Monetization: {offers} offer(s) configured`)
    end
```

- [ ] **Step 3: Document the pass effect and the ids** — in `docs/guides/how-to-publish.md`, a short section:
  a pass/product is declared in the game's manifest with an `AssetId` you create in the dashboard, an
  optional `Effect` (`Coins`) and its `Value`; with `AssetId` unset the catalogue entry cannot exist, so the
  game simply sells nothing and says so at boot.

- [ ] **Step 4: Build, run the gate, update the index and commit** —
  `./scripts/verify.sh`, then
  `git add -A && git commit -m "feat(orb-rush): report its funnel and declare the coins pass"`

---

## Self-Review

**Spec coverage:** §8 (a pass that grants a passive effect is the revenue path; the receipt ledger from Plan 6
already pays products), §6 (`Analytics` becomes live), §5.1 (every new link is a lazy `ctx.get` through a
public API). Nothing here needs a human beyond creating the pass assets, which is a platform step.

**Placeholder scan:** no TBD/TODO. Task 1's server step carries two explicit implementer notes (clear the
per-player map on leave; the client never sees analytics), because both are easy to forget and neither would
fail the gate.

**Type consistency:** `Funnel.resolve` returns the step names its server uses;
`Monetization.effectValue` is what `Economy`'s lazy lookup calls; `Ledger.apply` keeps its old two-argument
behaviour (the multiplier defaults to 1), so Plan 5's callers and tests stay valid.

**Review Focus:** a step outside the funnel (Task 1), `Analytics` with a partial composition (Task 1), a
broken effect (Task 2), a multiplied spend (Task 2), and a player with no pass (Task 2).
