--!strict
local Parents = {
    coin_packs = "store",
    passes = "store",
    upgrades = "store",
    wheel = "rewards",
    daily = "rewards",
    quests = "rewards",
    mastery = "rewards",
    playtime = "rewards",
    season = "rewards",
    codes = "rewards",
    odds = "eggs",
    egg_options = "eggs",
    pet_options = "pets",
    spin_odds = "wheel",
    enchant_odds = "tools",
}

return function(tab: string?): string?
    if not tab then
        return nil
    end
    if tab:sub(1, 4) == "egg:" then
        return "eggs"
    elseif tab:sub(1, 8) == "product:" then
        local key = tab:sub(9)
        if key == "spins_x5" then
            return "wheel"
        end
        return if key == "season_pass_premium" or key == "skip_pass_tier" then "season" else "store"
    end
    return Parents[tab]
end
