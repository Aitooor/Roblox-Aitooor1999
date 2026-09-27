--!strict
-- Coin Rush's own rule, and the only thing this game writes: a round lasts `ROUND_SECONDS`,
-- a pickup scores **for that round**, and the best round a player ever had is what the board
-- ranks. Everything else is a capability the manifest composes.
--
-- The player list is injected rather than fetched, so the rule itself is pure and testable
-- without Roblox: the host passes the real `Players:GetPlayers()`, a test passes a fake.

local Round = {}

local ROUND_SECONDS = 60
local SCORE_COUNTER = "rush_score"
local BEST_COUNTER = "rush_best"

export type PlayerList = () -> { any }

-- `apis` is what the runner returns: the public API of every capability the manifest
-- composed. If one the rule needs is missing, that fails here, at boot, and says which.
local function need(apis: any, id: string): any
    local capability = apis[id]
    if capability == nil then
        error(`Coin Rush needs the {id} capability`, 2)
    end
    return capability
end

function Round.start(apis: any, players: PlayerList)
    local timers = need(apis, "Timers")
    local collectables = need(apis, "Collectables")
    local progress = need(apis, "Progress")
    local persistence = need(apis, "Persistence")

    local function beginRound(player: any)
        progress.set(player, SCORE_COUNTER, 0)
    end

    -- A player who joins mid-round starts this round at zero, not at someone else's score.
    persistence.loaded:connect(beginRound)

    collectables.collected:connect(function(player: any, value: number)
        progress.add(player, SCORE_COUNTER, value)
    end)

    timers.expired:connect(function()
        -- Close the round: the best score wins, the arena starts over, and the clock runs.
        for _, player in ipairs(players()) do
            local score = progress.get(player, SCORE_COUNTER)
            if score > progress.get(player, BEST_COUNTER) then
                progress.set(player, BEST_COUNTER, score)
            end
        end
        collectables.reset()
        for _, player in ipairs(players()) do
            beginRound(player)
        end
        timers.start(ROUND_SECONDS)
    end)

    timers.start(ROUND_SECONDS)

    return { seconds = ROUND_SECONDS, counter = SCORE_COUNTER, best = BEST_COUNTER }
end

return Round
