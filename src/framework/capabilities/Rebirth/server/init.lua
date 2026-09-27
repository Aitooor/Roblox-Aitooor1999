--!strict
-- Rebirth (server): the only place a prestige happens. It asks the pure rules what to do,
-- applies exactly that, and tells the listeners when it did.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prestige = require(ReplicatedStorage.Framework.Capabilities.Rebirth.Prestige)

local Rebirth = { Id = "Rebirth" }

local COUNT_COUNTER = "rebirth_count"

function Rebirth.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Rebirth) == "table" then
        settings = ctx.Config.Rebirth
    end

    local levels = Prestige.levels(ctx.Config)
    local resettable = Prestige.resettable(ctx.Config)

    local function countOf(player: Player): number
        return persistence.get(player).stats[COUNT_COUNTER] or 0
    end

    local api = {
        levels = levels,
        -- A game with no UI sets this, so the loop runs without a button.
        autoRebirth = settings.AutoRebirth == true,
        connection = nil,
        count = countOf,
        multiplier = function(player: Player): number
            return Prestige.multiplier(levels, countOf(player))
        end,
        next = function(player: Player): Prestige.Next?
            return Prestige.next(levels, countOf(player))
        end,
    }

    -- One rebirth, and only when the pure rules allow it. A rebirth resets the balance, so
    -- there is never a second one to take from the same coins: the price is the reset.
    api.rebirth = function(player: Player): (boolean, string?, number)
        local result = Prestige.plan(levels, resettable, countOf(player), persistence.get(player).coins)
        if not result.Ok or result.Plan == nil then
            return false, result.Reason, 0
        end

        local plan = result.Plan
        -- The count goes up first, so the multiplier this rebirth earned is the one the next
        -- grant uses; then the reset, which never touches what the game kept.
        persistence.setCounter(player, COUNT_COUNTER, plan.Count)
        for _, counter in ipairs(plan.Resets) do
            persistence.setCounter(player, counter, 0)
        end
        persistence.setCoins(player, 0)

        -- `Persistence` is silent, so the HUD and the analytics would not see the reset.
        local economy = ctx.get("Economy")
        if economy then
            economy.add(player, 0, "rebirth")
        end
        return true, nil, plan.Multiplier
    end

    return api
end

function Rebirth.Start(ctx: any, api: any)
    if not api.autoRebirth then
        return
    end

    local economy = ctx.get("Economy")
    if not economy then
        return
    end

    -- **Income only.** A purchase also fires `changed`, and a spend must never trigger a
    -- prestige that would zero what the player just bought or paid Robux for.
    api.connection = economy.changed:connect(function(player: Player, _balance: number, amount: number)
        if amount > 0 then
            api.rebirth(player)
        end
    end)
end

function Rebirth.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
end

return Rebirth
