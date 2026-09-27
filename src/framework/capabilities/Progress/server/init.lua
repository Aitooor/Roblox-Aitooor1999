--!strict
-- Progress (server): named counters kept in the player's profile, and the milestones
-- they cross. The maths lives in the pure module; this only reads and writes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Milestones = require(ReplicatedStorage.Framework.Capabilities.Progress.Milestones)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Progress = { Id = "Progress" }
local DEFAULT_THRESHOLDS: { number } = { 1, 10, 100, 1000 }

function Progress.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local crossed = Signal.new()
    local changed = Signal.new()

    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Progress) == "table" then
        settings = ctx.Config.Progress
    end
    local thresholds: { number } = if type(settings.Milestones) == "table"
        then settings.Milestones
        else DEFAULT_THRESHOLDS

    return {
        crossed = crossed,
        changed = changed,
        thresholds = thresholds,
        get = function(player: Player, counter: string): number
            return persistence.get(player).stats[counter] or 0
        end,
        -- Writes a counter outright, for a game whose score is per round rather than
        -- cumulative (a round starts at zero). It does not fire `crossed`: a milestone is
        -- something a counter passes, not something it is put on.
        set = function(player: Player, counter: string, value: number): number
            persistence.setCounter(player, counter, value)
            return value
        end,
        add = function(player: Player, counter: string, amount: number): number
            local before = persistence.get(player).stats[counter] or 0
            local after = before + amount
            persistence.setCounter(player, counter, after)
            -- Fires after the counter is written, so a listener that reads it sees
            -- the new value; `crossed` is the milestone-only view of the same change.
            changed:fire(player, counter, after)
            for _, threshold in ipairs(Milestones.crossed(before, after, thresholds)) do
                crossed:fire(player, counter, threshold)
            end
            return after
        end,
    }
end

return Progress
