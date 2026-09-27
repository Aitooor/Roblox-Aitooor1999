--!strict
-- Analytics (server): the numbers a game is judged by. It reports by itself, from
-- whatever is composed: a capability that is not there simply does not report, and
-- nothing here ever throws into the game.
--
-- The subscriptions are made in `Start`, not in `Init`: the capabilities this reports
-- on initialise after this one, so looking them up earlier would find nothing.

local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Funnel = require(ReplicatedStorage.Framework.Capabilities.Analytics.Funnel)

local Analytics = { Id = "Analytics" }

function Analytics.Init(ctx: any): any
    local settings = Funnel.resolve(ctx.Config)
    local log = ctx.Logger
    local reported: { [Player]: { [string]: boolean } } = {}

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

    if log then
        log:info(`analytics: funnel {settings.Name} with {#settings.Funnel} step(s)`)
    end

    return { settings = settings, logStep = logStep, logEconomy = logEconomy, reported = reported }
end

function Analytics.Start(ctx: any, api: any)
    local settings = api.settings
    local logStep = api.logStep
    local logEconomy = api.logEconomy

    -- Whatever is composed reports; whatever is not simply does not. Every lookup is
    -- guarded, so Analytics works in any composition.
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local collectables = ctx.get("Collectables")
    local shop = ctx.get("Shop")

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
        collectables.collected:connect(function(player: Player)
            logStep(player, settings.Steps.FirstCollectable)
        end)
    end
    if shop then
        shop.purchased:connect(function(player: Player)
            logStep(player, settings.Steps.Shop)
        end)
    end

    -- Per-player state must not outlive the player.
    local players = ctx.Players
    if players then
        players.leaving:connect(function(player: Player)
            api.reported[player] = nil
        end)
    end
end

return Analytics
