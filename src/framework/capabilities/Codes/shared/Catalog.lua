--!strict
-- Read-only promo code lookup, single-use validation, and client snapshots.

local Normalizer = require("./Normalizer")
local Types = require("./Types")

export type CodeEntry = Types.CodeEntry
export type Row = Types.Row

local Catalog = {}

function Catalog.lookup(entries: { CodeEntry }, rawCode: any): CodeEntry?
    local code = Normalizer.normalize(rawCode)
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

function Catalog.canRedeem(
    entries: { CodeEntry },
    rawCode: any,
    redeemed: { [string]: boolean }?
): (boolean, string?, CodeEntry?)
    local normalized = Normalizer.normalize(rawCode)
    if normalized == "" then
        return false, "enter a code", nil
    end
    local entry = Catalog.lookup(entries, normalized)
    if not entry then
        return false, "invalid code", nil
    end
    if redeemed and redeemed[entry.Code] == true then
        return false, "already redeemed", entry
    end
    return true, nil, entry
end

function Catalog.snapshot(entries: { CodeEntry }, redeemed: { [string]: boolean }): { Row }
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

return Catalog
