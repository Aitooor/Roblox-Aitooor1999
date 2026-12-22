--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local ids = require(shared.MonetizationIds)
local availability = require(shared.ProductAvailability)
local prices = require(script.Parent.ProductPrices)
local theme = require(script.Parent.UiTheme)

return function(key: string, t: any, add: any, remotes: any, navigate: any, refresh: () -> ())
    local product = ids.byKey(key, game.GameId)
    if not product then
        return
    end
    add(product.label, theme.GOLD, nil)
    if key == "spins_x5" then
        add(t("odds"), theme.BG_TOP, function()
            navigate("spin_odds")
        end)
    elseif key == "secret_egg_pack" then
        add(t("odds") .. "\n" .. t("egg_glitch"), theme.BG_TOP, function()
            require(script.Parent.OddsView).select("secret_glitch_egg")
            navigate("odds")
        end)
    end
    local price = prices.get(product.id, product.kind, refresh)
    if price and (product.kind == "pass" or availability[key]) then
        add(t("buy") .. "\nR$ " .. tostring(price), theme.GREEN, function()
            remotes.BuyRobuxItem:FireServer(key)
        end)
    else
        add(t("unavailable"), theme.BG_DARK, nil)
    end
    add(t("store"), theme.BG_TOP, function()
        navigate("store")
    end)
end
