--!strict
-- Reads and validates the configured item catalog, falling back to the defaults.

local Defaults = require("./Defaults")
local Stats = require("./Stats")
local Types = require("./Types")

local Catalog = {}

function Catalog.normalise(config: any): { Types.Item }
    local section = if type(config) == "table" and type(config.Inventory) == "table" then config.Inventory else nil
    local rawItems = if section and type(section.Items) == "table"
        then section.Items
        elseif section and type(section.Catalog) == "table" then section.Catalog
        else nil

    if rawItems == nil then
        return Defaults.catalog()
    end

    if #rawItems == 0 then
        error("Inventory.Items must not be empty", 2)
    end

    local result: { Types.Item } = {}
    local seen: { [string]: boolean } = {}
    for index, raw in ipairs(rawItems) do
        if type(raw) ~= "table" then
            error(`Inventory.Items[{index}] must be a table`, 2)
        end
        local entry: { [string]: any } = raw :: any
        local id = entry.Id
        if type(id) ~= "string" or id == "" then
            error(`Inventory.Items[{index}].Id must be a non-empty string`, 2)
        end
        if seen[id] then
            error(`Inventory.Items: duplicate item id "{id}"`, 2)
        end
        seen[id] = true

        local slot = entry.Slot
        if type(slot) ~= "string" or not Types.isSlot(slot) then
            error(`Inventory.Items[{index}].Slot must be Weapon, Armor, or Accessory`, 2)
        end

        local rarity = if entry.Rarity == nil then "Common" else entry.Rarity
        if type(rarity) ~= "string" or not Types.isRarity(rarity) then
            error(`Inventory.Items[{index}].Rarity must be Common, Rare, Epic, or Legendary`, 2)
        end

        local name = if entry.Name == nil then id else entry.Name
        if type(name) ~= "string" or name == "" then
            error(`Inventory.Items[{index}].Name must be a non-empty string`, 2)
        end

        table.insert(result, {
            Id = id,
            Name = name,
            Slot = slot :: Types.Slot,
            Rarity = rarity :: Types.Rarity,
            Stats = Stats.normalise(entry.Stats, `Inventory.Items[{index}]`),
        })
    end

    return result
end

return Catalog
