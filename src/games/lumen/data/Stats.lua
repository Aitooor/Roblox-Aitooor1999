--!strict
-- Lumen 0.8.4 base attribute metadata and class passive modifiers.

local Stats = {}

Stats.KEYS = { "STR", "AGI", "VIT", "INT", "DEX", "LUK" }

Stats.DESCRIPTIONS = {
    "Fuerza · daño cuerpo a cuerpo",
    "Agilidad · velocidad de ataque",
    "Vitalidad · vida y defensa",
    "Inteligencia · magia, SP y cura",
    "Destreza · precisión, arco y casteo",
    "Suerte · probabilidad de crítico",
}

function Stats.initialAttr(): { number }
    return { 1, 1, 1, 1, 1, 1 }
end

function Stats.passiveMod(classId: number, rank: { number }): { [string]: any }
    local n = rank[4] or 0
    local x, y = rank[7] or 0, rank[8] or 0
    local statBonuses: { [string]: number } = {}
    local mod: { [string]: any } = { StatBonuses = statBonuses }

    if classId == 2 then
        statBonuses.DEX = 2 * n
        mod.Crit, mod.CritCap = x, 75
        mod.Delay, mod.DelayFloor = -0.012 * y, 0.29
    elseif classId == 3 then
        statBonuses.INT = n
        mod.Def = math.floor((rank[14] or 0) / 2)
        mod.Hp = (rank[14] or 0) * 4
        mod.Sp = 4 * (rank[16] or 0)
        mod.Fire = 1 + 0.02 * (rank[13] or 0)
        mod.SpRegen = 1 + math.floor(n / 3)
        mod.RestSp = y
    elseif classId == 4 then
        statBonuses.AGI = 2 * n
        mod.Atk = y
        mod.Crit, mod.CritCap = 2 * x, 75
    elseif classId == 5 then
        statBonuses.ATK = 2 * n
        mod.Def = math.floor(x / 2)
        mod.Hp = 7 * y
        mod.HpRegen = 2
    elseif classId == 6 then
        statBonuses.INT = n
        mod.Hp = 10 * n
        mod.Sp = 3 * x
        mod.SpRegen, mod.HpRegen = 1, 1
    elseif classId == 1 then
        mod.Hp = 9 * n
        mod.Def = math.floor(n / 2) + math.floor(x / 2)
        mod.Atk = y
        mod.HpRegen = 2
    end
    return mod
end

return Stats
