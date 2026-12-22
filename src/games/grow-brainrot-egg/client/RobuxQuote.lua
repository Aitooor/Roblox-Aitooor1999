--!strict
local market = game:GetService("MarketplaceService")
local ids = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.MonetizationIds)
local theme = require(script.Parent.UiTheme)

return function(offer: any, t: (string) -> string, buy: (string) -> (), redraw: () -> ())
    local product = ids.byKey(offer.itemId, game.GameId)
    local id = if offer.fallback then offer.productId else if product then product.id else 0
    local infoType = if product
            and not offer.fallback
            and product.kind == "pass"
        then Enum.InfoType.GamePass
        else Enum.InfoType.Product
    local price: number? = nil
    local loaded = false
    local function draw(add: any)
        if not offer.direct then
            add(t("need_coins") .. "\n" .. t(offer.label or "buy"), theme.BG_TOP, nil)
        end
        if offer.fallback then
            add(t("coins_pack") .. "\n+" .. tostring(offer.amount), theme.GOLD, nil)
            add(t("tier") .. "\n" .. tostring(offer.tier) .. " / 4", theme.BG_TOP, nil)
        end
        if price then
            add(t("robux_fast") .. "\nR$ " .. tostring(price), theme.GREEN, function()
                buy(if offer.fallback then "fallback" else offer.itemId)
            end)
        elseif loaded or not id or id <= 0 then
            add(t("unavailable"), theme.BG_DARK, nil)
        else
            add("…", theme.BG_DARK, nil)
        end
    end
    if id and id > 0 then
        task.defer(function()
            local ok, info = pcall(market.GetProductInfoAsync, market, id, infoType)
            loaded = true
            if ok and type(info.PriceInRobux) == "number" and info.PriceInRobux > 0 and info.IsForSale ~= false then
                price = info.PriceInRobux
            end
            redraw()
        end)
    end
    return draw
end
