--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local pack = require(shared.LocalePack)
local ClientLocale = require(script.Parent.ClientLocale)

local function describe(d: any): string
    local locale = ClientLocale.get()
    local es = locale == "es"
    if d.kind == "sell" then
        return string.format(
            if es then "Vender %d mascotas\n+%d monedas\n−%d CPS" else "Sell %d pets\n+%d coins\n−%d CPS",
            d.count,
            d.payout,
            d.loss
        )
    elseif d.kind == "feed" then
        return string.format(
            if es then "Alimentar huevo\n%s ×%d\n+%d energía" else "Feed egg\n%s ×%d\n+%d energy",
            d.name,
            d.count,
            d.energy
        )
    end
    if d.kind == "rebirth" then
        local taskName = require(script.Parent.JourneyText)(d.challenge)
        local goal = (if d.ready then "✓ " else "• ") .. taskName
        local pets = if es then "Conservas" else "Pets kept"
        local damage = if es then "Daño" else "Pet damage"
        return string.format(
            "%s  R%d    •    %d $\n%s\n%s: %d    •    +1 💎\n%s → 75 $\n×%g CPS    •    %s ×%g",
            if es then "Renacer" else "Rebirth",
            d.level,
            d.cost,
            goal,
            pets,
            d.count,
            d.balance,
            d.factor,
            damage,
            d.damage
        )
    end
    local name = if d.kind == "egg" then pack.t(locale, d.name) .. " ×" .. d.count else d.name
    local bonus = if d.kind == "zone" then (if es then "Gratis en R" else "Free at R") .. d.level else ""
    return string.format("%s\n%d $\n%d → %d\n%s", name, d.cost, d.balance, math.max(0, d.balance - d.cost), bonus)
end

return describe
