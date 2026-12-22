--!strict
-- Pure monetization catalog in crisp Spanish (paste real Creator Dashboard IDs before prod launch).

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
    p("x2_luck", "pass", 99, "\u{1F340} x2 Suerte"),
    p("x4_luck", "pass", 299, "\u{1F340} x4 Suerte"),
    p("triple_hatch", "pass", 199, "\u{1F95A} Triple Eclosi\u{00F3}n"),
    p("super_magnet", "pass", 149, "\u{1F9F2} S\u{00FA}per Im\u{00E1}n"),
    p("x2_coins", "pass", 249, "\u{1F4B0} x2 Monedas"),
    p("x2_damage", "pass", 199, "\u{2694} x2 Da\u{00F1}o"),
    p("vip", "pass", 349, "\u{1F451} VIP + Aura"),
    p("super_speed", "pass", 149, "\u{26A1} S\u{00FA}per Velocidad"),
    p("instant_hatch", "product", 19, "\u{2728} Eclosi\u{00F3}n R\u{00E1}pida"),
    p("server_meteor_shower", "product", 99, "\u{2604} Lluvia Meteoros"),
    p("server_glitch_boss", "product", 149, "\u{1F47E} Jefe Glitch"),
    p("boost_x5_15m", "product", 49, "\u{1F525} Boost x5 (15m)"),
    p("boost_x10_30m", "product", 129, "\u{1F680} Boost x10 (30m)"),
    p("skip_rebirth", "product", 79, "\u{2B06} Saltar Renacer"),
    p("secret_egg_pack", "product", 199, "\u{1F48E} 3 Huevos Secretos"),
    p("spins_x5", "product", 79, "\u{1F3A1} 5 Giros Ruleta"),
    p("season_pass_premium", "product", 299, "\u{1F3C6} Pase Temporada"),
    p("skip_pass_tier", "product", 39, "\u{23E9} Saltar Nivel"),
    p("flash_sale", "product", 149, "\u{1F4A5} Oferta Flash"),
    p("gift_vip", "product", 349, "\u{1F381} Regalar VIP"),
    p("avatar_5", "product", 249, "Oni Meteor Samurai"),
    p("avatar_6", "product", 349, "Glitch Overlord"),
    p("avatar_7", "product", 399, "Galaxy Dragon Knight"),
}

-- Columns: DEV and production. Keep the product IDs isolated by universe.
local IDS: { [string]: { number } } = {
    x2_luck = { 2132610677, 2132172609 },
    x4_luck = { 2132196464, 2132166651 },
    triple_hatch = { 2129288561, 2132754607 },
    super_magnet = { 2132640497, 2130654592 },
    x2_coins = { 2129668528, 2132424511 },
    x2_damage = { 2132142195, 2128894860 },
    vip = { 2129108789, 2129548805 },
    super_speed = { 2130750802, 2130804866 },
    boost_x5_15m = { 3749794283, 3749793629 },
    boost_x10_30m = { 3749794287, 3749793637 },
    skip_rebirth = { 3749794297, 3749793646 },
    secret_egg_pack = { 3749794301, 3749793653 },
    spins_x5 = { 3749794309, 3749793660 },
    season_pass_premium = { 3749794314, 3749793666 },
    skip_pass_tier = { 3749794321, 3749793675 },
    avatar_5 = { 3749794329, 3749793685 },
    avatar_6 = { 3749794337, 3749793698 },
    avatar_7 = { 3749794342, 3749793708 },
}
local BY_KEY: { [string]: ProductSpec } = {}
for _, item in ipairs(LIST) do
    BY_KEY[item.key] = item
end

local cache: { [number]: { ProductSpec } } = {}
function MonetizationIds.list(universeId: number?): { ProductSpec }
    local column = if universeId == 10791950585 then 1 elseif universeId == 10792505334 then 2 else nil
    if not column or not universeId then
        return LIST
    end
    if not cache[universeId] then
        local configured = {}
        for _, spec in LIST do
            local copy = table.clone(spec)
            copy.id = if IDS[spec.key] then IDS[spec.key][column] else 0
            table.insert(configured, copy)
        end
        cache[universeId] = configured
    end
    return cache[universeId]
end

function MonetizationIds.byKey(key: string, universeId: number?): ProductSpec?
    if not universeId then
        return BY_KEY[key]
    end
    for _, spec in MonetizationIds.list(universeId) do
        if spec.key == key then
            return spec
        end
    end
    return nil
end

return MonetizationIds
