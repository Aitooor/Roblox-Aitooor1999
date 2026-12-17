--!strict
-- Pure resource meter configuration and defaults: no Roblox APIs.

local Spec = {}

export type MeterSpec = {
    Id: string,
    Title: string,
    Max: number,
    Start: number,
    DrainPerSecond: number,
    RegenPerSecond: number,
    Color: { number },
}

local DEFAULT_METERS: { MeterSpec } = {
    {
        Id = "Stamina",
        Title = "STAMINA",
        Max = 100,
        Start = 100,
        DrainPerSecond = 0,
        RegenPerSecond = 8,
        Color = { 80, 220, 140 },
    },
    {
        Id = "Shield",
        Title = "SHIELD",
        Max = 50,
        Start = 50,
        DrainPerSecond = 0,
        RegenPerSecond = 2,
        Color = { 90, 180, 255 },
    },
}

local function validColor(raw: any): { number }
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
    return { 120, 220, 255 }
end

local function parseMeter(raw: any): MeterSpec?
    if type(raw) ~= "table" or type(raw.Id) ~= "string" or raw.Id == "" then
        return nil
    end
    local maxVal = if type(raw.Max) == "number" and raw.Max > 0 then raw.Max else 100
    local startVal = if type(raw.Start) == "number" then math.clamp(raw.Start, 0, maxVal) else maxVal
    local drain = if type(raw.DrainPerSecond) == "number" and raw.DrainPerSecond >= 0 then raw.DrainPerSecond else 0
    local regen = if type(raw.RegenPerSecond) == "number" and raw.RegenPerSecond >= 0 then raw.RegenPerSecond else 0
    local title = if type(raw.Title) == "string" and raw.Title ~= "" then raw.Title else string.upper(raw.Id)
    return {
        Id = raw.Id,
        Title = title,
        Max = maxVal,
        Start = startVal,
        DrainPerSecond = drain,
        RegenPerSecond = regen,
        Color = validColor(raw.Color),
    }
end

function Spec.defaults(): { MeterSpec }
    local copy: { MeterSpec } = {}
    for _, meter in ipairs(DEFAULT_METERS) do
        local cloned = table.clone(meter)
        cloned.Color = table.clone(meter.Color)
        table.insert(copy, cloned)
    end
    return copy
end

function Spec.resolve(config: any): { MeterSpec }
    local rawSection = if type(config) == "table" then config.ResourceMeter else nil
    if type(rawSection) ~= "table" then
        return Spec.defaults()
    end
    local rawList = if type(rawSection.Meters) == "table" then rawSection.Meters else rawSection
    if type(rawList) ~= "table" or #rawList == 0 then
        return Spec.defaults()
    end
    local resolved: { MeterSpec } = {}
    for _, entry in ipairs(rawList) do
        local parsed = parseMeter(entry)
        if parsed then
            table.insert(resolved, parsed)
        end
    end
    return if #resolved > 0 then resolved else Spec.defaults()
end

return Spec
