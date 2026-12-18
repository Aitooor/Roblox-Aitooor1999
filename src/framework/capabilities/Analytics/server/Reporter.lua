--!strict
-- Analytics Reporter: wraps Roblox AnalyticsService calls with per-player step
-- deduplication and pcall guards so analytics never throws into the game.

local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Funnel = require(ReplicatedStorage.Framework.Capability.Analytics.Funnel)

local Reporter = {}

export type ReportedMap = { [Player]: { [string]: boolean } }

function Reporter.new(settings: any, reported: ReportedMap)
    -- One report per player per step, so a step measures a player and not a signal.
    -- A name outside the funnel is ignored rather than reported as a step nobody reads.
    local function logStep(player: Player, step: string)
        if Funnel.index(settings.Funnel, step) == nil then
            return
        end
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
        local flow = if amount < 0 then Enum.AnalyticsEconomyFlowType.Sink else Enum.AnalyticsEconomyFlowType.Source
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

    return {
        logStep = logStep,
        logEconomy = logEconomy,
    }
end

return Reporter
