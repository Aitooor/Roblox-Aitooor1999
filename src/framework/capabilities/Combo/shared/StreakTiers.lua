--!strict
-- StreakTiers: tier definitions, defaults, and config normalisation for Combo.

export type Tier = {
    MinCount: number,
    Multiplier: number,
    Label: string,
    Fever: boolean?,
}

export type Config = {
    WindowSeconds: number,
    FeverThreshold: number,
    Tiers: { Tier },
}

export type State = {
    Count: number,
    LastHitAt: number,
    ExpiresAt: number,
}

local DEFAULT_WINDOW_SECONDS = 4.5
local DEFAULT_FEVER_THRESHOLD = 20

local DEFAULT_TIERS: { Tier } = {
    { MinCount = 0, Multiplier = 1, Label = "x1" },
    { MinCount = 3, Multiplier = 1.5, Label = "x1.5 NICE!" },
    { MinCount = 6, Multiplier = 2.0, Label = "x2.0 GREAT!" },
    { MinCount = 12, Multiplier = 3.0, Label = "x3.0 UNSTOPPABLE!" },
    { MinCount = 20, Multiplier = 5.0, Label = "x5.0 FEVER MODE!" },
}

local function cloneTiers(source: { any }): { Tier }
    local tiers: { Tier } = {}
    for _, entry in ipairs(source) do
        if
            type(entry) == "table"
            and type(entry.MinCount) == "number"
            and type(entry.Multiplier) == "number"
            and type(entry.Label) == "string"
        then
            table.insert(tiers, {
                MinCount = entry.MinCount,
                Multiplier = entry.Multiplier,
                Label = entry.Label,
                Fever = if type(entry.Fever) == "boolean" then entry.Fever else nil,
            })
        end
    end
    table.sort(tiers, function(a: Tier, b: Tier): boolean
        return a.MinCount < b.MinCount
    end)
    return tiers
end

local StreakTiers = {}

function StreakTiers.normalise(raw: any): Config
    local cfg = if type(raw) == "table" then raw else {}
    local windowSeconds = if type(cfg.WindowSeconds) == "number" and cfg.WindowSeconds > 0
        then cfg.WindowSeconds
        else DEFAULT_WINDOW_SECONDS
    local feverThreshold = if type(cfg.FeverThreshold) == "number" and cfg.FeverThreshold >= 0
        then cfg.FeverThreshold
        else DEFAULT_FEVER_THRESHOLD
    local customTiers = if type(cfg.Tiers) == "table" then cloneTiers(cfg.Tiers) else {}
    local tiers = if #customTiers > 0 then customTiers else cloneTiers(DEFAULT_TIERS)

    return {
        WindowSeconds = windowSeconds,
        FeverThreshold = feverThreshold,
        Tiers = tiers,
    }
end

return StreakTiers
