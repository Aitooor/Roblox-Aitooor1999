--!strict
local Packs = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.FallbackPacks)
local Prices = require(script.Parent.ProductPrices)
local Format = require(script.Parent.NumberFormat)
local Theme = require(script.Parent.UiTheme)

return function(state: any, remotes: any, t: any, add: any, refresh: () -> ())
    for _, pack in Packs.list(state.fallbackUses or 0, game.GameId) do
        local price = Prices.get(pack.productId, "product", refresh)
        local name = "+" .. Format.compact(pack.amount) .. " " .. t("coins")
        local detail = if price
            then "R$ " .. tostring(price) .. " · " .. t("tier") .. " " .. pack.tier
            else t("unavailable")
        add(
            name .. "\n" .. detail,
            Theme.GOLD,
            if price
                then function()
                    remotes.BuyRobuxItem:FireServer("coins:" .. tostring(pack.amount))
                end
                else nil
        )
    end
end
