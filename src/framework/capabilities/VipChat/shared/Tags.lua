--!strict
-- Pure VipChat rank/prestige tag resolver: no Roblox APIs, deterministic, unit-tested.

local Tags = {}

export type Tag = {
    Label: string,
    Color: { number },
}

export type Tier = {
    Min: number,
    Label: string,
    Color: { number },
}

export type Config = {
    Counter: string,
    Tiers: { Tier },
}

local DEFAULT_COUNTER = "prestige"

local DEFAULT_TIERS: { Tier } = {
    { Min = 0, Label = "ROOKIE", Color = { 180, 190, 210 } },
    { Min = 10, Label = "WARRIOR", Color = { 90, 200, 255 } },
    { Min = 50, Label = "LEGEND", Color = { 255, 195, 65 } },
}

Tags.DEFAULT_COUNTER = DEFAULT_COUNTER
Tags.DEFAULT_TIERS = DEFAULT_TIERS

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

function Tags.resolveConfig(config: any): Config
    local raw = if type(config) == "table" then config.VipChat else nil
    if type(raw) ~= "table" then
        return {
            Counter = DEFAULT_COUNTER,
            Tiers = cloneTiers(DEFAULT_TIERS),
        }
    end

    local counter = if type(raw.Counter) == "string" and raw.Counter ~= "" then raw.Counter else DEFAULT_COUNTER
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
                    Color = validColor(entry.Color, DEFAULT_TIERS[1].Color),
                })
            end
        end
    end

    if #tiers == 0 then
        tiers = cloneTiers(DEFAULT_TIERS)
    end

    return {
        Counter = counter,
        Tiers = tiers,
    }
end

function Tags.resolve(value: number, tiers: { Tier }?): Tag
    local list = if tiers and #tiers > 0 then tiers else DEFAULT_TIERS
    local best: Tier? = nil
    local lowest: Tier = list[1]

    for _, tier in ipairs(list) do
        if tier.Min < lowest.Min then
            lowest = tier
        end
        if value >= tier.Min and (not best or tier.Min >= best.Min) then
            best = tier
        end
    end

    local chosen = best or lowest
    return {
        Label = chosen.Label,
        Color = table.clone(chosen.Color),
    }
end

return Tags
