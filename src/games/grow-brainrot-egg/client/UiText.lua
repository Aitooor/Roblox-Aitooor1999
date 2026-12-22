--!strict
-- Thin wrapper delegating all UI labels to the 12-language ClientLocale store.

local ClientLocale = require(script.Parent.ClientLocale)

local ALIAS: { [string]: string } = {
    pets = "ui_pets",
    rewards = "ui_rewards",
    wheel = "ui_wheel",
    season = "ui_season",
    tools = "ui_tools",
    eggs = "ui_eggs",
    fuse = "ui_fuse",
    rebirth = "ui_rebirth",
    trade = "ui_trade",
    settings = "ui_settings",
    plot = "ui_plot",
    plaza = "ui_plaza",
    coin_packs = "ui_coin_packs",
    passes = "ui_passes",
    upgrades = "ui_upgrades",
    quests = "ui_quests",
    mastery = "ui_mastery",
    playtime = "ui_playtime",
    codes = "ui_codes",
    egg_options = "ui_egg_options",
    egg = "ui_egg",
    product = "ui_product",
    robux = "ui_robux",
    daily = "ui_daily",
    next_spin = "ui_next_spin",
    five_spins = "ui_five_spins",
    bag = "ui_bag",
    pet_options = "ui_pet_options",
    best_pets = "ui_best_pets",
    filter = "ui_filter",
    all = "ui_all",
    rare = "ui_rare",
    fuseable = "ui_fuseable",
}

return function(key: string): string
    local mapped = ALIAS[key] or key
    return ClientLocale.t(mapped)
end
