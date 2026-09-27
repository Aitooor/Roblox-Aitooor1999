--!strict
-- Rebirth (server): the only place a prestige happens. It validates on the server, resets
-- exactly what the rules allow, and exposes the multiplier Economy composes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prestige = require(ReplicatedStorage.Framework.Capabilities.Rebirth.Prestige)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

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
    local reborn = Signal.new()

    local function countOf(player: Player): number
        return persistence.get(player).stats[COUNT_COUNTER] or 0
    end

    return {
        reborn = reborn,
        levels = levels,
        -- A game with no UI sets this, so the loop runs without a button.
        autoRebirth = settings.AutoRebirth == true,
        count = countOf,
        multiplier = function(player: Player): number
            return Prestige.multiplier(levels, countOf(player))
        end,
        next = function(player: Player): Prestige.Next?
            return Prestige.next(levels, countOf(player))
        end,
        rebirth = function(player: Player): (boolean, string?, number)
            local step = Prestige.next(levels, countOf(player))
            if step == nil then
                return false, "no rebirth left", 0
            end
            if not Prestige.available(levels, countOf(player), persistence.get(player).coins) then
                return false, "not enough coins", 0
            end

            -- The count goes up first, so the multiplier this rebirth earned is the one the
            -- next grant uses; then the reset, which never touches what `Prestige.KEEP` lists.
            persistence.setCounter(player, COUNT_COUNTER, step.Index)
            for _, counter in ipairs(resettable) do
                persistence.setCounter(player, counter, 0)
            end
            persistence.setCoins(player, 0)
            reborn:fire(player, step.Index, step.Multiplier)
            return true, nil, step.Multiplier
        end,
    }
end

function Rebirth.Start(ctx: any, api: any)
    if not api.autoRebirth then
        return
    end

    -- A player who can afford it gets it: with no button, this is what makes the loop run.
    -- `rebirth` refuses anything unaffordable, so a re-entrant event is harmless.
    local economy = ctx.get("Economy")
    if economy then
        economy.changed:connect(function(player: Player)
            api.rebirth(player)
        end)
    end
end

return Rebirth
