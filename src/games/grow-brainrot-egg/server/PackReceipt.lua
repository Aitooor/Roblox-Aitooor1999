--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local packs = require(shared.FallbackPacks)
local grant = require(shared.FallbackGrant)
local state = require(script.Parent.PlayerState)
local offers = require(script.Parent.FallbackOffers)
local busy: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

return function(player: Player, info: any): Enum.ProductPurchaseDecision?
    local pack = packs.byProduct(info.ProductId, game.GameId)
    if not pack then
        return nil
    end
    local retry = Enum.ProductPurchaseDecision.NotProcessedYet
    if busy[player] or not state.peek(player) then
        return retry
    end
    busy[player] = true
    local ok, saved = pcall(function()
        grant(state.get(player), info.PurchaseId, pack.amount)
        return state.save(player)
    end)
    busy[player] = nil
    if not ok or not saved then
        return retry
    end
    require(script.Parent.AnalyticsHub).coinSource(
        player,
        pack.amount,
        state.get(player).coins,
        Enum.AnalyticsEconomyTransactionType.IAP.Name,
        "coins_" .. tostring(pack.amount)
    )
    offers.delivered(player)
    state.sync(player)
    return Enum.ProductPurchaseDecision.PurchaseGranted
end
