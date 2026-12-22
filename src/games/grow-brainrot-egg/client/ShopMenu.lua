--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local Ids = require(shared.MonetizationIds)
local Availability = require(shared.ProductAvailability)
local Prices = require(script.Parent.ProductPrices)
local Theme = require(script.Parent.UiTheme)
local text = require(script.Parent.UiText)

local artByProduct = {
    x2_luck = "fuse",
    x4_luck = "fuse",
    triple_hatch = "eggs",
    super_magnet = "coins",
    x2_coins = "coins",
    x2_damage = "tools",
    super_speed = "auto",
    vip = "avatars",
    skip_rebirth = "rebirth",
    secret_egg_pack = "eggs",
    spins_x5 = "wheel",
    season_pass_premium = "rewards",
    skip_pass_tier = "rewards",
}

return function(tab: string, state: any, remotes: any, t: any, add: any, navigate: any, refresh: () -> ())
    if tab == "coin_packs" then
        require(script.Parent.CoinShop)(state, remotes, t, add, refresh)
    elseif tab == "store" then
        for _, entry in ipairs({ { "coin_packs", "coins" }, { "passes", "avatars" }, { "upgrades", "fuse" } }) do
            add(text(entry[1]), Theme.GOLD, function()
                navigate(entry[1])
            end, entry[2])
        end
        require(script.Parent.GiftPanel).render(state, remotes, t, add)
    elseif tab == "passes" or tab == "upgrades" then
        local passes = tab == "passes"
        for _, prod in ipairs(Ids.list(game.GameId)) do
            if (prod.kind == "pass") ~= passes or (not passes and not Availability[prod.key]) then
                continue
            end
            local owned = passes and state.ownedPasses and state.ownedPasses[prod.key]
            local price = Prices.get(prod.id, prod.kind, refresh)
            local caption = if owned then t("purchased") elseif price then "R$ " .. price else t("unavailable")
            local name = prod.label:gsub("^[\128-\255][^ ]* +", "")
            local avatar = tonumber(prod.key:match("^avatar_(%d+)$") or "")
            local art = if avatar then { kind = "avatar", id = avatar } else artByProduct[prod.key] or "fuse"
            add(
                name .. "\n" .. caption,
                if owned then Theme.GREEN else Theme.BG_TOP,
                if not owned and price
                    then function()
                        navigate("product:" .. prod.key)
                    end
                    else nil,
                art
            )
        end
    else
        return false
    end
    return true
end
