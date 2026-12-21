--!strict
-- Compact i18n dictionary (en/es complete, fallback to en). Zero tofu glyphs.

local LocalePack = {}

local EN: { [string]: string } = {
    title = "Grow a Brainrot Egg!",
    coins = "COINS",
    cps = "/s",
    rebirth = "REBIRTH",
    tools = "TOOLS",
    eggs = "EGGS",
    collection = "BOOK",
    avatars = "AVATARS",
    store = "STORE",
    rewards = "REWARDS",
    buy = "BUY",
    owned = "EQUIPPED",
    equip = "EQUIP",
    hatch = "HATCH",
    claim = "CLAIM",
    spin_now = "SPIN WHEEL",
    boss_title = "MEGA METEOR BOSS",
    boss_soon = "Boss in",
    need_coins = "NEED MORE COINS?",
    robux_fast = "BUY NOW WITH ROBUX",
    tutorial_1 = "1. Hit a glowing meteor!",
    tutorial_2 = "2. Buy & hatch a Brainrot Egg!",
    tutorial_3 = "3. Watch coins grow every second!",
    egg_meteor = "Meteor Egg",
    egg_crystal = "Crystal Egg",
    egg_neon = "Neon Egg",
    egg_galaxy = "Galaxy Egg",
    egg_glitch = "Secret Glitch Egg",
    tool_wood = "Wooden Bat",
    tool_stone = "Stone Mallet",
    tool_crystal = "Crystal Pick",
    tool_gold = "Gold Breaker",
    tool_neon = "Neon Hammer",
    tool_rainbow = "Rainbow Smasher",
    tool_galaxy = "Galaxy Blade",
    tool_glitch = "Glitch Crusher",
    climate_clear = "Clear Sky",
    climate_gold = "Gold Rain",
    climate_neon = "Neon Storm",
    climate_galaxy = "Galaxy Eclipse",
    climate_glitch = "Glitch Surge",
}

local ES: { [string]: string } = {
    coins = "MONEDAS",
    tools = "PICOS",
    eggs = "HUEVOS",
    collection = "LIBRO",
    avatars = "AVATARES",
    store = "TIENDA",
    rewards = "PREMIOS",
    buy = "COMPRAR",
    owned = "EQUIPADO",
    equip = "EQUIPAR",
    hatch = "ABRIR",
    claim = "RECLAMAR",
    spin_now = "GIRAR RULETA",
    boss_title = "MEGAMETEORITO JEFE",
    boss_soon = "Jefe en",
    need_coins = "TE FALTAN MONEDAS?",
    robux_fast = "COMPRAR CON ROBUX",
    tutorial_1 = "1. Golpea un meteorito brillante!",
    tutorial_2 = "2. Compra y abre un Huevo Brainrot!",
    tutorial_3 = "3. Mira crecer tus monedas/s!",
    egg_meteor = "Huevo Meteorito",
    egg_crystal = "Huevo Cristal",
    egg_neon = "Huevo Neon",
    egg_galaxy = "Huevo Galaxia",
    egg_glitch = "Huevo Glitch Secreto",
    tool_wood = "Bate de Madera",
    tool_stone = "Mazo de Piedra",
    tool_crystal = "Pico de Cristal",
    tool_gold = "Rompe Oro",
    tool_neon = "Martillo Neon",
    tool_rainbow = "Aplastador Arcoiris",
    tool_galaxy = "Hoja Galaxia",
    tool_glitch = "Triturador Glitch",
    climate_clear = "Cielo Despejado",
    climate_gold = "Lluvia de Oro",
    climate_neon = "Tormenta Neon",
    climate_galaxy = "Eclipse Galaxia",
    climate_glitch = "Falla Glitch",
}

function LocalePack.t(locale: string?, key: string): string
    local code = if type(locale) == "string" then string.sub(string.lower(locale), 1, 2) else "en"
    if code == "es" and ES[key] then
        return ES[key]
    end
    return EN[key] or key
end

return LocalePack
