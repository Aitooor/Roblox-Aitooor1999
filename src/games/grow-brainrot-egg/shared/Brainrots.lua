--!strict
-- Pure catalog of 20 Brainrot creatures across 5 rarities.

export type Brainrot = {
    id: string,
    name: string,
    rarity: string,
    baseCps: number,
    color: { number },
    accent: { number },
    weight: number,
}

local Brainrots = {}

local function e(
    id: string,
    name: string,
    rarity: string,
    cps: number,
    c: { number },
    a: { number },
    w: number
): Brainrot
    return { id = id, name = name, rarity = rarity, baseCps = cps, color = c, accent = a, weight = w }
end

local LIST: { Brainrot } = {
    e("skibi_slime", "Skibi Slime", "Common", 2, { 104, 224, 146 }, { 48, 120, 86 }, 40),
    e("bonk_duck", "Bonk Duck", "Common", 3, { 255, 222, 74 }, { 255, 138, 42 }, 36),
    e("oof_frog", "Oof Frog", "Common", 4, { 98, 206, 98 }, { 244, 255, 128 }, 32),
    e("mew_cat", "Mew Cat", "Common", 5, { 244, 186, 228 }, { 128, 72, 168 }, 28),
    e("taco_crab", "Taco Crab", "Common", 6, { 255, 152, 82 }, { 255, 224, 96 }, 24),
    e("rizz_doge", "Rizz Doge", "Rare", 12, { 238, 192, 114 }, { 188, 136, 255 }, 22),
    e("drip_penguin", "Drip Penguin", "Rare", 16, { 76, 156, 255 }, { 255, 255, 255 }, 19),
    e("yeet_panda", "Yeet Panda", "Rare", 21, { 240, 240, 250 }, { 42, 42, 68 }, 16),
    e("sigma_capy", "Sigma Capy", "Rare", 26, { 186, 132, 82 }, { 255, 208, 72 }, 14),
    e("banana_bot", "Banana Bot", "Epic", 55, { 255, 232, 64 }, { 72, 226, 255 }, 12),
    e("neon_shark", "Neon Shark", "Epic", 72, { 62, 236, 255 }, { 188, 92, 255 }, 10),
    e("pizza_dino", "Pizza Dino", "Epic", 95, { 255, 112, 72 }, { 255, 220, 68 }, 8),
    e("turbo_axolotl", "Turbo Axolotl", "Epic", 120, { 255, 128, 206 }, { 98, 255, 206 }, 7),
    e("meteor_goblin", "Meteor Goblin", "Mythic", 280, { 148, 86, 255 }, { 255, 128, 62 }, 5),
    e("cosmic_shrimp", "Cosmic Shrimp", "Mythic", 360, { 255, 92, 168 }, { 98, 198, 255 }, 4),
    e("laser_llama", "Laser Llama", "Mythic", 480, { 255, 244, 108 }, { 255, 58, 128 }, 3),
    e("omega_frog", "Omega Frog", "Mythic", 620, { 68, 255, 178 }, { 188, 136, 255 }, 2.5),
    e("glitch_cat", "Glitch Cat", "Secret", 1400, { 255, 52, 138 }, { 56, 255, 224 }, 1.4),
    e("galaxy_brain", "Galaxy Brain", "Secret", 2200, { 126, 72, 255 }, { 255, 212, 72 }, 0.9),
    e("void_capy_king", "Void Capy King", "Secret", 3600, { 38, 26, 74 }, { 255, 208, 64 }, 0.5),
}

local BY_ID: { [string]: Brainrot } = {}
for _, item in ipairs(LIST) do
    BY_ID[item.id] = item
end

function Brainrots.list(): { Brainrot }
    return LIST
end

function Brainrots.byId(id: string): Brainrot?
    return BY_ID[id]
end

return Brainrots
