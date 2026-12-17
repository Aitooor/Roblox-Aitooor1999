--!strict
-- Pure BossBar spec and helpers: no Roblox APIs, deterministic, unit-tested.

local Spec = {}

export type Config = {
    Title: string,
    Width: number,
    BarColor: { number },
}

export type BossState = {
    active: boolean,
    name: string,
    hp: number,
    maxHp: number,
}

local DEFAULTS: Config = {
    Title = "BOSS",
    Width = 420,
    BarColor = { 210, 48, 64 },
}

local function validColor(raw: any, fallback: { number }): { number }
    if type(raw) == "table" and #raw == 3 then
        local r, g, b = raw[1], raw[2], raw[3]
        if type(r) == "number" and type(g) == "number" and type(b) == "number" then
            return {
                math.clamp(math.round(r), 0, 255),
                math.clamp(math.round(g), 0, 255),
                math.clamp(math.round(b), 0, 255),
            }
        end
    end
    return table.clone(fallback)
end

function Spec.resolve(config: any): Config
    local raw = if type(config) == "table" then config.BossBar else nil
    if type(raw) ~= "table" then
        return {
            Title = DEFAULTS.Title,
            Width = DEFAULTS.Width,
            BarColor = table.clone(DEFAULTS.BarColor),
        }
    end
    local title = if type(raw.Title) == "string" and raw.Title ~= "" then raw.Title else DEFAULTS.Title
    local width = if type(raw.Width) == "number" and raw.Width >= 200 then raw.Width else DEFAULTS.Width
    return {
        Title = title,
        Width = width,
        BarColor = validColor(raw.BarColor, DEFAULTS.BarColor),
    }
end

function Spec.progress(hp: number, maxHp: number): number
    if maxHp <= 0 or hp <= 0 then
        return 0
    end
    return math.clamp(hp / maxHp, 0, 1)
end

function Spec.formatHp(hp: number, maxHp: number): string
    local safeHp = math.max(0, math.round(hp))
    local safeMax = math.max(0, math.round(maxHp))
    return `{safeHp} / {safeMax}`
end

function Spec.selectBoss(enemiesList: { any }, defaultTitle: string?): BossState
    local fallbackName = if type(defaultTitle) == "string" and defaultTitle ~= "" then defaultTitle else DEFAULTS.Title
    for _, enemy in ipairs(enemiesList) do
        if type(enemy) == "table" and enemy.archetype == "Boss" and enemy.alive and (enemy.hp or 0) > 0 then
            local name = if type(enemy.name) == "string" and enemy.name ~= "" then enemy.name else fallbackName
            return {
                active = true,
                name = name,
                hp = enemy.hp,
                maxHp = enemy.maxHp or enemy.hp,
            }
        end
    end
    return {
        active = false,
        name = "",
        hp = 0,
        maxHp = 0,
    }
end

return Spec
