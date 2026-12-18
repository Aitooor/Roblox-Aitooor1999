--!strict
-- CatalogNormalise: validates and normalises raw RobuxStore manifest config.

local CatalogDefaults = require("./CatalogDefaults")
local CatalogTypes = require("./CatalogTypes")

local VALID_KINDS: { [string]: boolean } = {
    bundle = true,
    pass = true,
    starter = true,
    boost = true,
}

local VALID_BADGES: { [string]: boolean } = {
    ["BEST VALUE"] = true,
    LIMITED = true,
    POPULAR = true,
    [""] = true,
}

local function nonNegNumber(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value < 0 then
        error(`RobuxStore: {label} must be a non-negative number`)
    end
    return value
end

local function normaliseItem(raw: any): CatalogTypes.StoreItem
    if type(raw) ~= "table" or type(raw.Id) ~= "string" or raw.Id == "" then
        error("RobuxStore: item Id must be a non-empty string")
    end
    local kind = raw.Kind or "bundle"
    if type(kind) ~= "string" or not VALID_KINDS[kind] then
        error(`RobuxStore: invalid Kind for {raw.Id}`)
    end
    local badge = if raw.Badge == nil then "" else raw.Badge
    if type(badge) ~= "string" or not VALID_BADGES[badge] then
        error(`RobuxStore: invalid Badge for {raw.Id}`)
    end
    local oneTime = if raw.OneTime ~= nil then raw.OneTime == true else (kind == "pass" or kind == "starter")

    return {
        Id = raw.Id,
        Title = if type(raw.Title) == "string" and raw.Title ~= "" then raw.Title else raw.Id,
        Kind = kind :: CatalogTypes.ProductKind,
        Robux = nonNegNumber(raw.Robux, 0, `{raw.Id}.Robux`),
        ProductId = nonNegNumber(raw.ProductId, 0, `{raw.Id}.ProductId`),
        PassId = nonNegNumber(raw.PassId, 0, `{raw.Id}.PassId`),
        Coins = nonNegNumber(raw.Coins, 0, `{raw.Id}.Coins`),
        BonusPercent = nonNegNumber(raw.BonusPercent, 0, `{raw.Id}.BonusPercent`),
        Badge = badge :: CatalogTypes.BadgeKind,
        PerkKey = if type(raw.PerkKey) == "string" then raw.PerkKey else "",
        OneTime = oneTime,
    }
end

local CatalogNormalise = {}

function CatalogNormalise.normalise(config: any): CatalogTypes.Catalog
    local section = if type(config) == "table" then (config.RobuxStore or config) else nil
    local rawItems = if type(section) == "table" then section.Items else nil
    local source: { any } = if type(rawItems) == "table" and #rawItems > 0 then rawItems else CatalogDefaults.ITEMS

    local items: { CatalogTypes.StoreItem } = {}
    local byId: { [string]: CatalogTypes.StoreItem } = {}
    local byProductId: { [number]: CatalogTypes.StoreItem } = {}
    local byPassId: { [number]: CatalogTypes.StoreItem } = {}

    local function indexAsset(
        map: { [number]: CatalogTypes.StoreItem },
        assetId: number,
        item: CatalogTypes.StoreItem,
        label: string
    )
        if assetId > 0 then
            if map[assetId] then
                error(`RobuxStore: duplicate {label} {assetId}`)
            end
            map[assetId] = item
        end
    end

    for _, raw in ipairs(source) do
        local item = normaliseItem(raw)
        if byId[item.Id] then
            error(`RobuxStore: duplicate item Id '{item.Id}'`)
        end
        byId[item.Id] = item
        indexAsset(byProductId, item.ProductId, item, "ProductId")
        indexAsset(byPassId, item.PassId, item, "PassId")
        table.insert(items, item)
    end

    return { Items = items, ById = byId, ByProductId = byProductId, ByPassId = byPassId }
end

return CatalogNormalise
