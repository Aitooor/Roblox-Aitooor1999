--!strict
local locale = game:GetService("LocalizationService").RobloxLocaleId
local spanish = locale:sub(1, 2) == "es"
local labels = {
    pets = { "MIS PETS BRAINROT", "MY BRAINROT PETS" },
    rewards = { "PREMIOS Y RULETA", "REWARDS AND WHEEL" },
    wheel = { "RULETA GRATIS", "FREE WHEEL" },
    season = { "PASE DE BATALLA", "BATTLE PASS" },
    tools = { "HERRAMIENTAS", "TOOLS" },
    eggs = { "HUEVOS", "EGGS" },
    fuse = { "FUSIÓN x3", "FUSION x3" },
    rebirth = { "RENACER", "REBIRTH" },
    trade = { "INTERCAMBIO", "TRADE" },
    settings = { "AJUSTES", "SETTINGS" },
    plot = { "PARCELA", "PLOT" },
    plaza = { "PLAZA", "PLAZA" },
    coin_packs = { "PAQUETES DE MONEDAS", "COIN PACKS" },
    passes = { "PASES", "PASSES" },
    upgrades = { "MEJORAS", "BOOSTS" },
    quests = { "MISIONES", "QUESTS" },
    mastery = { "COLECCIÓN", "COLLECTION" },
    playtime = { "TIEMPO JUGADO", "PLAYTIME" },
    codes = { "CÓDIGOS", "CODES" },
    egg_options = { "AJUSTES DE HUEVO", "EGG SETTINGS" },
    egg = { "HUEVO", "EGG" },
    product = { "TIENDA", "SHOP" },
    robux = { "CONFIRMAR COMPRA", "CONFIRM PURCHASE" },
    daily = { "REGALO DIARIO", "DAILY GIFT" },
    next_spin = { "PRÓXIMO GIRO GRATIS", "NEXT FREE SPIN" },
    five_spins = { "5 GIROS CON ROBUX", "5 SPINS WITH ROBUX" },
    bag = { "EN MI MOCHILA", "IN MY BAG" },
    pet_options = { "CUIDAR PETS", "PET CARE" },
    best_pets = { "MEJORES PETS", "BEST PETS" },
    filter = { "FILTRO", "FILTER" },
    all = { "Todas", "All" },
    rare = { "Raras", "Rare" },
    fuseable = { "Fusionables", "Can fuse" },
}
return function(key: string): string
    local entry = labels[key]
    return if entry then entry[if spanish then 1 else 2] else key
end
