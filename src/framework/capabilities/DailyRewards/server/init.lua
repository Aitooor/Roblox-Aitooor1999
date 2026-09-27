--!strict
-- DailyRewards (server): one claim a day, kept in the profile's counter namespace so
-- no schema field is needed. The day comes from the server's clock, so a player cannot
-- pick it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Streak = require(ReplicatedStorage.Framework.Capabilities.DailyRewards.Streak)

local DailyRewards = { Id = "DailyRewards" }

local DAY_SECONDS = 86400
local STREAK_COUNTER = "daily_streak"
local DAY_COUNTER = "daily_day"
local DEFAULT_CYCLE = { 10, 20, 30, 50, 75, 100, 200 }

function DailyRewards.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.DailyRewards) == "table" then
        settings = ctx.Config.DailyRewards
    end
    local options: Streak.Options = {
        Cycle = if type(settings.Cycle) == "table" then settings.Cycle else DEFAULT_CYCLE,
    }

    local function today(): number
        return math.floor(os.time() / DAY_SECONDS)
    end

    local function stateOf(player: Player): Streak.State
        local stats = persistence.get(player).stats
        return { Day = stats[DAY_COUNTER], Streak = stats[STREAK_COUNTER] or 0 }
    end

    return {
        status = function(player: Player): Streak.Result
            return Streak.evaluate(stateOf(player), today(), options)
        end,
        claim = function(player: Player): (boolean, string?, number)
            local result = Streak.evaluate(stateOf(player), today(), options)
            if not result.Claimable then
                return false, result.Reason, 0
            end

            -- The day is recorded before the coins are paid: a crash mid-claim may cost
            -- one reward, but the same day can never be paid twice.
            persistence.setCounter(player, DAY_COUNTER, today())
            persistence.setCounter(player, STREAK_COUNTER, result.Streak)
            economy.add(player, result.Coins, "daily")
            return true, nil, result.Coins
        end,
        autoClaim = settings.AutoClaim ~= false,
        connection = nil,
    }
end

function DailyRewards.Start(ctx: any, api: any)
    if not api.autoClaim then
        return
    end
    -- Claimed on join by default: a daily reward that needs a button nobody built is a
    -- reward nobody gets. A game with its own claim UI sets AutoClaim = false.
    local persistence = ctx.get("Persistence")
    api.connection = persistence.loaded:connect(function(player: Player)
        api.claim(player)
    end)
end

function DailyRewards.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
end

return DailyRewards
