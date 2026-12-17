--!strict
-- Pure promo code registry: case-insensitive normalisation, single-use validation,
-- coin reward lookup, and deterministic snapshots for the client.

local Registry = {}

export type CodeEntry = {
    Code: string,
    Coins: number,
    Label: string,
}

export type Row = {
    Code: string,
    Label: string,
    Coins: number,
    Redeemed: boolean,
    Redeemable: boolean,
}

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

function Registry.normalize(raw: any): string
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
    local code = Registry.normalize(raw.Code)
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

function Registry.normalise(config: any): { CodeEntry }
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

function Registry.rewardKey(code: string): string
    return `code_{Registry.normalize(code)}`
end

function Registry.lookup(entries: { CodeEntry }, rawCode: any): CodeEntry?
    local code = Registry.normalize(rawCode)
    if code == "" then
        return nil
    end
    for _, entry in ipairs(entries) do
        if entry.Code == code then
            return entry
        end
    end
    return nil
end

function Registry.canRedeem(
    entries: { CodeEntry },
    rawCode: any,
    redeemed: { [string]: boolean }?
): (boolean, string?, CodeEntry?)
    local normalized = Registry.normalize(rawCode)
    if normalized == "" then
        return false, "enter a code", nil
    end
    local entry = Registry.lookup(entries, normalized)
    if not entry then
        return false, "invalid code", nil
    end
    if redeemed and redeemed[entry.Code] == true then
        return false, "already redeemed", entry
    end
    return true, nil, entry
end

function Registry.snapshot(entries: { CodeEntry }, redeemed: { [string]: boolean }): { Row }
    local rows: { Row } = {}
    for _, entry in ipairs(entries) do
        local isRedeemed = redeemed[entry.Code] == true
        table.insert(rows, {
            Code = entry.Code,
            Label = entry.Label,
            Coins = entry.Coins,
            Redeemed = isRedeemed,
            Redeemable = not isRedeemed,
        })
    end
    return rows
end

return Registry
