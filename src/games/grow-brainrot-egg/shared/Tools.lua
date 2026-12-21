--!strict
-- Pure catalog of 8 progressive meteor pickaxes/hammers.

export type ToolSpec = {
    id: string,
    nameKey: string,
    damage: number,
    cooldown: number,
    mutationBonus: number,
    cost: number,
    color: { number },
}

local Tools = {}

local function e(id: string, key: string, dmg: number, cd: number, mb: number, cost: number, c: { number }): ToolSpec
    return { id = id, nameKey = key, damage = dmg, cooldown = cd, mutationBonus = mb, cost = cost, color = c }
end

local LIST: { ToolSpec } = {
    e("wooden_bat", "tool_wood", 5, 0.45, 1.0, 0, { 196, 148, 92 }),
    e("stone_mallet", "tool_stone", 12, 0.42, 1.05, 100, { 164, 174, 192 }),
    e("crystal_pick", "tool_crystal", 28, 0.38, 1.15, 550, { 92, 224, 255 }),
    e("gold_breaker", "tool_gold", 65, 0.35, 1.3, 2400, { 255, 210, 62 }),
    e("neon_hammer", "tool_neon", 150, 0.32, 1.5, 10000, { 82, 255, 168 }),
    e("rainbow_smasher", "tool_rainbow", 340, 0.29, 1.8, 45000, { 255, 102, 206 }),
    e("galaxy_blade", "tool_galaxy", 780, 0.26, 2.2, 180000, { 174, 106, 255 }),
    e("glitch_crusher", "tool_glitch", 1800, 0.22, 3.0, 750000, { 255, 56, 128 }),
}

local BY_ID: { [string]: ToolSpec } = {}
for _, item in ipairs(LIST) do
    BY_ID[item.id] = item
end

function Tools.list(): { ToolSpec }
    return LIST
end

function Tools.byId(id: string): ToolSpec?
    return BY_ID[id]
end

return Tools
