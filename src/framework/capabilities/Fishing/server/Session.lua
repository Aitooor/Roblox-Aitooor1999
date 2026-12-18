--!strict
-- Per-player reel state: the server owns the sweet-spot zone and rejects spam reels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catch = require(ReplicatedStorage.Framework.Capability.Fishing.Catch)

local Session = {}

function Session.new(config: Catch.Config)
    local lastReel: { [Player]: number } = {}
    local api = {}

    function api.reel(player: Player, cursor: any, luck: number): Catch.Result?
        local now = os.clock()
        if now - (lastReel[player] or -10) < 0.5 or type(cursor) ~= "number" then
            return nil
        end
        lastReel[player] = now
        local grade = Catch.evaluateTiming(cursor, 0.5, config.ZoneWidth, config.PerfectRatio)
        return Catch.rollCatch(config, grade, luck)
    end

    function api.clear(player: Player)
        lastReel[player] = nil
    end

    return api
end

return Session
