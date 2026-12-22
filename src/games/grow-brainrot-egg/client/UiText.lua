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
}
return function(key: string): string
    local entry = labels[key]
    return if entry then entry[if spanish then 1 else 2] else key
end
