--!strict
-- Pure monetization catalog (paste real Creator Dashboard IDs before prod launch).

export type ProductSpec = {
    key: string,
    id: number,
    kind: string,
    robux: number,
    label: string,
}

local MonetizationIds = {}

local function p(key: string, kind: string, robux: number, label: string): ProductSpec
    return { key = key, id = 0, kind = kind, robux = robux, label = label }
end

local LIST: { ProductSpec } = {
    p("x2_luck", "pass", 99, "x2 Luck"),
    p("x4_luck", "pass", 299, "x4 Luck"),
    p("triple_hatch", "pass", 199, "Triple Hatch"),
    p("super_magnet", "pass", 149, "Super Magnet"),
    p("x2_coins", "pass", 249, "x2 Coins"),
    p("x2_damage", "pass", 199, "x2 Damage"),
    p("vip", "pass", 349, "VIP Tag+Aura"),
    p("super_speed", "pass", 149, "Super Speed"),
    p("instant_hatch", "product", 19, "Instant Hatch"),
    p("server_meteor_shower", "product", 99, "Meteor Shower"),
    p("server_glitch_boss", "product", 149, "Glitch Boss"),
    p("boost_x5_15m", "product", 49, "x5 Boost 15m"),
    p("boost_x10_30m", "product", 129, "x10 Boost 30m"),
    p("skip_rebirth", "product", 79, "Skip Rebirth"),
    p("secret_egg_pack", "product", 199, "Secret Eggs x3"),
    p("spins_x5", "product", 79, "5x Spins"),
    p("season_pass_premium", "product", 299, "Season Pass"),
    p("skip_pass_tier", "product", 39, "Skip Tier"),
    p("flash_sale", "product", 149, "Flash Sale"),
    p("gift_vip", "product", 349, "Gift VIP"),
}

local BY_KEY: { [string]: ProductSpec } = {}
for _, item in ipairs(LIST) do
    BY_KEY[item.key] = item
end

function MonetizationIds.list(): { ProductSpec }
    return LIST
end

function MonetizationIds.byKey(key: string): ProductSpec?
    return BY_KEY[key]
end

return MonetizationIds
