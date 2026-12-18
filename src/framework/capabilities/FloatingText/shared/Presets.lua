--!strict
-- Default style presets and colour/scale validation for FloatingText.

export type Style = {
    Color: { number },
    Scale: number,
    Prefix: string,
}

local Presets = {}

Presets.DEFAULTS = {
    normal = { Color = { 255, 255, 255 }, Scale = 1.0, Prefix = "" },
    crit = { Color = { 255, 185, 45 }, Scale = 1.5, Prefix = "CRIT! " },
    coin = { Color = { 255, 225, 60 }, Scale = 1.1, Prefix = "+" },
    xp = { Color = { 70, 230, 255 }, Scale = 1.05, Prefix = "+" },
    heal = { Color = { 90, 240, 120 }, Scale = 1.0, Prefix = "+" },
    fever = { Color = { 255, 80, 220 }, Scale = 1.7, Prefix = "" },
    lucky = { Color = { 255, 215, 70 }, Scale = 1.8, Prefix = "" },
} :: { [string]: Style }

function Presets.validColor(raw: any, fallback: { number }): { number }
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

function Presets.mergeStyles(rawStyles: any): { [string]: Style }
    local styles: { [string]: Style } = {}
    for key, def in pairs(Presets.DEFAULTS) do
        styles[key] = {
            Color = table.clone(def.Color),
            Scale = def.Scale,
            Prefix = def.Prefix,
        }
    end
    if type(rawStyles) ~= "table" then
        return styles
    end
    for key, entry in pairs(rawStyles :: { [any]: any }) do
        if type(key) == "string" and key ~= "" and type(entry) == "table" then
            local entryMap = entry :: { [string]: any }
            local base = styles[key] or Presets.DEFAULTS.normal
            local scale = if type(entryMap.Scale) == "number" and entryMap.Scale == entryMap.Scale
                then math.clamp(entryMap.Scale, 0.4, 4.0)
                else base.Scale
            local prefix = if type(entryMap.Prefix) == "string" then string.sub(entryMap.Prefix, 1, 16) else base.Prefix
            styles[key] = {
                Color = Presets.validColor(entryMap.Color, base.Color),
                Scale = scale,
                Prefix = prefix,
            }
        end
    end
    return styles
end

local MAX_COORD = 100000

function Presets.clampNum(raw: any, lo: number, hi: number, fallback: number): number
    if type(raw) ~= "number" or raw ~= raw then
        return fallback
    end
    return math.clamp(raw, lo, hi)
end

function Presets.normalisePos(pos: any): { number }
    if type(pos) == "table" then
        return {
            Presets.clampNum(pos[1] or pos.X or pos.x, -MAX_COORD, MAX_COORD, 0),
            Presets.clampNum(pos[2] or pos.Y or pos.y, -MAX_COORD, MAX_COORD, 0),
            Presets.clampNum(pos[3] or pos.Z or pos.z, -MAX_COORD, MAX_COORD, 0),
        }
    end
    if type(pos) == "userdata" or type(pos) == "vector" then
        local ok, x, y, z = pcall(function()
            return pos.X, pos.Y, pos.Z
        end)
        if ok then
            return {
                Presets.clampNum(x, -MAX_COORD, MAX_COORD, 0),
                Presets.clampNum(y, -MAX_COORD, MAX_COORD, 0),
                Presets.clampNum(z, -MAX_COORD, MAX_COORD, 0),
            }
        end
    end
    return { 0, 0, 0 }
end

return Presets
