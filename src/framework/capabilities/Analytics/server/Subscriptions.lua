--!strict
-- Analytics Subscriptions: connects Analytics reporting to whichever capabilities
-- are composed in the current game, and cleans up per-player state on leave.

local Subscriptions = {}

function Subscriptions.connect(ctx: any, api: any)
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

return Subscriptions
