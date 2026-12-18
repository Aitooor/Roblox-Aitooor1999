--!strict
-- Case-insensitive code normalization, config parsing, and entry validation.

local Types = require("./Types")

export type CodeEntry = Types.CodeEntry

local Normalizer = {}

local DEFAULTS: { CodeEntry } = {
    {
        Code = "WELCOME",
        Coins = 50,
        Label = "Welcome bonus",
    },
    {
        Code = "LAUNCH",
        Coins = 100,
        Label = "Launch celebration",
    },
}

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

function Normalizer.normalize(raw: any): string
    if type(raw) ~= "string" then
        return ""
    end
    local trimmed = string.match(raw, "^%s*(.-)%s*$") or ""
    return string.upper(trimmed)
end

local function normaliseEntry(raw: any): CodeEntry
    if type(raw) ~= "table" then
        error("code entry must be a table", 3)
    end
    local code = Normalizer.normalize(raw.Code)
    if code == "" then
        error("code must be a non-empty string", 3)
    end
    local coins = whole(if raw.Coins == nil then 50 else raw.Coins, `code {code} Coins`, 0)
    local label = if type(raw.Label) == "string" and raw.Label ~= "" then raw.Label else code
    return {
        Code = code,
        Coins = coins,
        Label = label,
    }
end

function Normalizer.normalise(config: any): { CodeEntry }
    local rawList = if type(config) == "table" and type(config.Codes) == "table" then config.Codes else nil
    if rawList == nil then
        rawList = DEFAULTS
    elseif type(rawList.Entries) == "table" then
        rawList = rawList.Entries
    end
    if #rawList == 0 then
        rawList = DEFAULTS
    end

    local entries: { CodeEntry } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawList) do
        local entry = normaliseEntry(raw)
        if seen[entry.Code] then
            error(`duplicate code "{entry.Code}"`, 2)
        end
        seen[entry.Code] = true
        table.insert(entries, entry)
    end
    return entries
end

function Normalizer.rewardKey(code: string): string
    return `code_{Normalizer.normalize(code)}`
end

return Normalizer
