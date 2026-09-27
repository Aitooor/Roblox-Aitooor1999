--!strict
-- Coin Rush's own rule, and the only thing this game writes: a round lasts `ROUND_SECONDS`,
-- a pickup scores, and the arena starts over when the clock runs out. Everything else is a
-- capability the manifest composes.

local Round = {}

local ROUND_SECONDS = 60
local SCORE_COUNTER = "rush_score"

function Round.start(apis: any)
    local timers = apis.Timers
    local collectables = apis.Collectables
    local progress = apis.Progress

    collectables.collected:connect(function(player: Player, value: number)
        progress.add(player, SCORE_COUNTER, value)
    end)

    timers.expired:connect(function()
        -- The pickups come back and the clock starts again: one round ends, the next begins.
        collectables.reset()
        timers.start(ROUND_SECONDS)
    end)

    timers.start(ROUND_SECONDS)

    return { seconds = ROUND_SECONDS, counter = SCORE_COUNTER }
end

return Round
