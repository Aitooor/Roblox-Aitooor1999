--!strict
local LocalePack = {}
local labels: { [string]: { string } } = {
    title = { "Grow a Brainrot Egg!", "Grow a Brainrot Egg!" },
    coins = { "COINS", "MONEDAS" },
    cps = { "/s", "/s" },
    rebirth = { "REBIRTH", "REBIRTH" },
    tools = { "TOOLS", "PICOS" },
    eggs = { "EGGS", "HUEVOS" },
    collection = { "BOOK", "LIBRO" },
    avatars = { "AVATARS", "AVATARES" },
    store = { "STORE", "TIENDA" },
    rewards = { "REWARDS", "PREMIOS" },
    buy = { "BUY", "COMPRAR" },
    owned = { "EQUIPPED", "EQUIPADO" },
    equip = { "EQUIP", "EQUIPAR" },
    hatch = { "HATCH", "ABRIR" },
    claim = { "CLAIM", "RECLAMAR" },
    spin_now = { "SPIN WHEEL", "GIRAR RULETA" },
    boss_title = { "MEGA METEOR BOSS", "MEGAMETEORITO JEFE" },
    boss_soon = { "Boss in", "Jefe en" },
    need_coins = { "NEED MORE COINS?", "TE FALTAN MONEDAS?" },
    robux_fast = { "BUY NOW WITH ROBUX", "COMPRAR CON ROBUX" },
    tutorial_1 = { "1. Hit a glowing meteor!", "1. Golpea un meteorito brillante!" },
    tutorial_2 = { "2. Buy & hatch a Brainrot Egg!", "2. Compra y abre un Huevo Brainrot!" },
    tutorial_3 = { "3. Watch coins grow every second!", "3. Mira crecer tus monedas/s!" },
    egg_meteor = { "Meteor Egg", "Huevo Meteorito" },
    egg_crystal = { "Crystal Egg", "Huevo Cristal" },
    egg_neon = { "Neon Egg", "Huevo Neon" },
    egg_galaxy = { "Galaxy Egg", "Huevo Galaxia" },
    egg_glitch = { "Secret Glitch Egg", "Huevo Glitch Secreto" },
    tool_wood = { "Wooden Bat", "Bate de Madera" },
    tool_stone = { "Stone Mallet", "Mazo de Piedra" },
    tool_crystal = { "Crystal Pick", "Pico de Cristal" },
    tool_gold = { "Gold Breaker", "Rompe Oro" },
    tool_neon = { "Neon Hammer", "Martillo Neon" },
    tool_rainbow = { "Rainbow Smasher", "Aplastador Arcoiris" },
    tool_galaxy = { "Galaxy Blade", "Hoja Galaxia" },
    tool_glitch = { "Glitch Crusher", "Triturador Glitch" },
    climate_clear = { "Clear Sky", "Cielo Despejado" },
    climate_gold = { "Gold Rain", "Lluvia de Oro" },
    climate_neon = { "Neon Storm", "Tormenta Neon" },
    climate_galaxy = { "Galaxy Eclipse", "Eclipse Galaxia" },
    climate_glitch = { "Glitch Surge", "Falla Glitch" },
    mut_normal = { "Normal", "Normal" },
    mut_gold = { "Gold", "Oro" },
    mut_ice = { "Ice", "Hielo" },
    mut_neon = { "Neon", "Neón" },
    mut_rainbow = { "Rainbow", "Arcoíris" },
    mut_galaxy = { "Galaxy", "Galaxia" },
    mut_glitch = { "Glitch", "Glitch" },
}

function LocalePack.t(locale: string?, key: string): string
    local pair = labels[key]
    local spanish = type(locale) == "string" and string.lower(locale):sub(1, 2) == "es"
    return if pair then pair[if spanish then 2 else 1] else key
end

return LocalePack
