--!strict
local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
local labels = {
    rebirth = { "Rebirth", "Renacer" },
    nest = { "Feed your giant egg", "Alimenta tu huevo gigante" },
    crystal = { "Break a crystal meteor", "Rompe un meteoro de cristal" },
    boss = { "Help defeat the boss", "Ayuda a derrotar al jefe" },
    gift = { "Hatch your free egg", "Abre tu huevo gratis" },
    mine = { "Smash a meteor", "Rompe un meteoro" },
    upgrade = { "Upgrade your pickaxe", "Mejora tu pico" },
    smash = { "Break meteors", "Rompe meteoros" },
    hatch = { "Hatch eggs", "Abre huevos" },
    fusion = { "Fuse pets", "Fusiona mascotas" },
}
return function(key: string): string
    local row = (labels :: { [string]: { string } })[key]
    return if row then row[if es then 2 else 1] else key
end
