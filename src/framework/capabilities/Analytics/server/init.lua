--!strict
-- Analytics (server): the numbers a game is judged by. It reports by itself, from
-- whatever is composed: a capability that is not there simply does not report, and
-- nothing here ever throws into the game.
--
-- The subscriptions are made in `Start`, not in `Init`: the capabilities this reports
-- on initialise after this one, so looking them up earlier would find nothing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Funnel = require(ReplicatedStorage.Framework.Capability.Analytics.Funnel)
local Reporter = require(script.Reporter)
local Subscriptions = require(script.Subscriptions)

local Analytics = { Id = "Analytics" }

function Analytics.Init(ctx: any): any
    local settings = Funnel.resolve(ctx.Config)
    local log = ctx.Logger
    local reported: Reporter.ReportedMap = {}
    local reporter = Reporter.new(settings, reported)

    if log then
        log:info(`analytics: funnel {settings.Name} with {#settings.Funnel} step(s)`)
    end

    return {
        settings = settings,
        logStep = reporter.logStep,
        logEconomy = reporter.logEconomy,
        reported = reported,
    }
end

function Analytics.Start(ctx: any, api: any)
    Subscriptions.connect(ctx, api)
end

return Analytics
