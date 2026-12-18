--!strict
-- Pure derived-stat calculator combining base attributes, gear bonuses and passives.

local Points = require("./Points")
local Types = require("./Types")

local Derive = {}

local function addBonus(totals: { [string]: number }, key: string?, amount: number)
    if key and totals[key] ~= nil then
        totals[key] += amount
    end
end

function Derive.calc(sheet: Types.Sheet, bonuses: { Types.Bonus }?, mod: Types.PassiveMod?): Types.Derived
    local totals: { [string]: number } = { ATK = 0, DEF = 0, MATK = 0 }
    for index, key in ipairs(Points.STAT_KEYS) do
        totals[key] = sheet.Attr[index] or 1
    end
    if bonuses then
        for _, bonus in ipairs(bonuses) do
            addBonus(totals, bonus.Stat, bonus.Amount)
        end
    end
    local extra: Types.PassiveMod = mod or ({} :: Types.PassiveMod)
    if extra.StatBonuses then
        for key, amount in pairs(extra.StatBonuses) do
            addBonus(totals, key, amount)
        end
    end

    local weapon = sheet.Weapon or "none"
    local isBow = weapon == "bow" or weapon == "dawn"
    local range = if isBow then math.min(38, 23 + math.floor(totals.DEX / 4)) else 6.7
    local atk = 5
        + sheet.Base
        - 1
        + totals.ATK
        + 2 * (if isBow then totals.DEX else totals.STR)
        + math.floor(totals.DEX / 3)
        + (extra.Atk or 0)
    local matk = 6 + sheet.Base + 2 * totals.INT + totals.MATK
    local def = totals.DEF + math.floor(totals.VIT / 4) + (extra.Def or 0)
    local hp = 92 + 8 * totals.VIT + 10 * (sheet.Base - 1) + (extra.Hp or 0)
    local sp = 37 + 3 * totals.INT + (extra.Sp or 0)
    local delay = math.max(0.32, 0.77 - 0.022 * totals.AGI - (if weapon == "dagger" then 0.09 else 0))
    if extra.Delay then
        delay = math.max(extra.DelayFloor or 0.29, delay + extra.Delay)
    end
    local crit = math.min(60, totals.LUK * 2)
    if extra.Crit then
        crit = math.min(extra.CritCap or 75, crit + extra.Crit)
    end
    local regen = 2 + math.floor(sheet.Base / 10) + math.floor(totals.INT / 12) + (extra.SpRegen or 0)
    local hpRegen = 1 + math.floor(sheet.Base / 6) + math.floor(totals.VIT / 7) + (extra.HpRegen or 0)
    local restSP = math.max(5, math.ceil(sp * 0.065)) + (extra.RestSp or 0)
    local restHP = math.ceil(hp * 0.035)

    return {
        STR = totals.STR,
        AGI = totals.AGI,
        VIT = totals.VIT,
        INT = totals.INT,
        DEX = totals.DEX,
        LUK = totals.LUK,
        ATK = atk,
        MATK = matk,
        DEF = def,
        hp = hp,
        sp = sp,
        weapon = weapon,
        range = range,
        delay = delay,
        crit = crit,
        fire = extra.Fire,
        regen = regen,
        hpRegen = hpRegen,
        restSP = restSP,
        restHP = restHP,
    }
end

return Derive
