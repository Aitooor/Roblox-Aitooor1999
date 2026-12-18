--!strict
-- Configuration validation and normalization for VipChat rank/prestige tags.

local TagTypes = require("./TagTypes")

export type Tier = TagTypes.Tier
export type Config = TagTypes.Config

local TagConfig = {}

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

local function cloneTiers(tiers: { Tier }): { Tier }
    local out: { Tier } = {}
    for _, tier in ipairs(tiers) do
        table.insert(out, {
            Min = tier.Min,
            Label = tier.Label,
            Color = table.clone(tier.Color),
        })
    end
    return out
end

function TagConfig.resolveConfig(config: any): Config
    local raw = if type(config) == "table" then config.VipChat else nil
    if type(raw) ~= "table" then
        return {
            Counter = TagTypes.DEFAULT_COUNTER,
            Tiers = cloneTiers(TagTypes.DEFAULT_TIERS),
        }
    end

    local counter = if type(raw.Counter) == "string" and raw.Counter ~= ""
        then raw.Counter
        else TagTypes.DEFAULT_COUNTER
    local tiers: { Tier } = {}
    if type(raw.Tiers) == "table" then
        for _, entry: any in ipairs(raw.Tiers) do
            if
                type(entry) == "table"
                and type(entry.Min) == "number"
                and type(entry.Label) == "string"
                and entry.Label ~= ""
            then
                table.insert(tiers, {
                    Min = entry.Min,
                    Label = entry.Label,
                    Color = validColor(entry.Color, TagTypes.DEFAULT_TIERS[1].Color),
                })
            end
        end
    end

    if #tiers == 0 then
        tiers = cloneTiers(TagTypes.DEFAULT_TIERS)
    end

    return {
        Counter = counter,
        Tiers = tiers,
    }
end

return TagConfig
