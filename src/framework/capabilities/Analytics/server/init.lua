--!strict
-- Analytics (server): the numbers a game is judged by. It only reports; it never
-- decides anything, and it never throws into the game if Roblox's service refuses.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Funnel = require(ReplicatedStorage.Framework.Capabilities.Analytics.Funnel)

local Analytics = { Id = "Analytics" }

function Analytics.Init(ctx: any): any
    local settings: any = {}
    if type(ctx.Config) == "table" and type(ctx.Config.Analytics) == "table" then
        settings = ctx.Config.Analytics
    end
    local funnelName = if type(settings.Name) == "string" then settings.Name else "Main"
    local steps = Funnel.normalise(ctx.Config)
    local reported: { [Player]: { [string]: boolean } } = {}

    Players.PlayerRemoving:Connect(function(player: Player)
        reported[player] = nil
    end)

    return {
        steps = steps,
        -- flow is "source" (coins earned) or "sink" (coins spent). Anything else is
        -- ignored: this capability reports, it never breaks the game that calls it.
        logEconomy = function(player: Player, flow: string, amount: number, balance: number)
            if flow ~= "source" and flow ~= "sink" then
                return
            end
            local flowType = if flow == "sink"
                then Enum.AnalyticsEconomyFlowType.Sink
                else Enum.AnalyticsEconomyFlowType.Source
            pcall(function()
                AnalyticsService:LogEconomyEvent(
                    player,
                    flowType,
                    "Coins",
                    amount,
                    balance,
                    Enum.AnalyticsEconomyTransactionType.Gameplay,
                    ""
                )
            end)
        end,
        -- A step is reported once per player.
        logStep = function(player: Player, step: string)
            if Funnel.index(steps, step) == nil then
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
                AnalyticsService:LogFunnelSteps(player, { { step = step, funnel = funnelName } })
            end)
        end,
    }
end

return Analytics
