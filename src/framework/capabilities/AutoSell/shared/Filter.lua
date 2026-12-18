--!strict
-- Pure AutoSell filter engine: rarity toggles, lock protection, and serialization.

local FilterTypes = require("./FilterTypes")

local Filter = {}
local DEFAULT_ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }

local function copyRarities(src: { [string]: boolean }?): { [string]: boolean }
    local out: { [string]: boolean } = { Common = true, Uncommon = true, Rare = false, Epic = false, Legendary = false }
    if type(src) == "table" then
        for k, v in pairs(src) do
            if type(k) == "string" then
                out[k] = v == true
            end
        end
    end
    return out
end

function Filter.new(rawCfg: any?): any
    local cfg = if type(rawCfg) == "table" then rawCfg else {}
    local enabled = cfg.Enabled == true
    local keepLocked = if cfg.KeepLocked == nil then true else cfg.KeepLocked == true
    local rarities: { [string]: boolean } = copyRarities(cfg.Rarities)

    local function shouldSell(item: FilterTypes.ItemCandidate): FilterTypes.Decision
        if not enabled then
            return { Sell = false, Reason = "Disabled" }
        elseif keepLocked and item.Locked == true then
            return { Sell = false, Reason = "Locked" }
        elseif type(item.Rarity) ~= "string" or rarities[item.Rarity] == nil then
            return { Sell = false, Reason = "UnknownRarity" }
        elseif rarities[item.Rarity] ~= true then
            return { Sell = false, Reason = "RarityProtected" }
        end
        return { Sell = true, Reason = "Matched" }
    end

    local function serialize(): FilterTypes.FilterConfig
        return { Enabled = enabled, KeepLocked = keepLocked, Rarities = table.clone(rarities) }
    end

    local function hydrate(raw: any)
        if type(raw) ~= "table" then
            return
        end
        if type(raw.Enabled) == "boolean" then
            enabled = raw.Enabled
        end
        if type(raw.KeepLocked) == "boolean" then
            keepLocked = raw.KeepLocked
        end
        if type(raw.Rarities) == "table" then
            for k, v in pairs(raw.Rarities) do
                if type(k) == "string" and type(v) == "boolean" then
                    rarities[k] = v
                end
            end
        end
    end

    return {
        isEnabled = function(): boolean
            return enabled
        end,
        setEnabled = function(v: boolean)
            enabled = v == true
        end,
        isKeepLocked = function(): boolean
            return keepLocked
        end,
        setKeepLocked = function(v: boolean)
            keepLocked = v == true
        end,
        toggleRarity = function(rarity: string): boolean
            if rarities[rarity] == nil then
                return false
            end
            rarities[rarity] = not rarities[rarity]
            return rarities[rarity]
        end,
        shouldSell = shouldSell,
        snapshot = function()
            local snap = serialize() :: any
            snap.Order = DEFAULT_ORDER
            return snap
        end,
        serialize = serialize,
        hydrate = hydrate,
    }
end

return Filter
