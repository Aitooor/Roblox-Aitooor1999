--!strict
-- Validates and normalises configured pet catalog entries.

local CatalogDefaults = require("./CatalogDefaults")
local CatalogTypes = require("./CatalogTypes")

export type Pet = CatalogTypes.Pet

local CatalogNormalise = {}

local function nonEmpty(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 3)
    end
    return value
end

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

local function positive(value: any, label: string, fallback: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value <= 0 then
        error(`{label} must be a positive number`, 3)
    end
    return value
end

local function rgb(value: any, label: string, fallback: { number }): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be an RGB table of 3 numbers`, 3)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local channel = value[index]
        if type(channel) ~= "number" or channel ~= channel or channel < 0 or channel > 255 then
            error(`{label}[{index}] must be between 0 and 255`, 3)
        end
        out[index] = math.floor(channel)
    end
    return out
end

local function normalisePet(raw: any): Pet
    if type(raw) ~= "table" then
        error("pet entry must be a table", 3)
    end
    local id = nonEmpty(raw.Id, "pet Id")
    local name = if raw.Name ~= nil then nonEmpty(raw.Name, `pet {id} Name`) else id
    local price = whole(if raw.Price == nil then 50 else raw.Price, `pet {id} Price`, 0)
    return {
        Id = id,
        Name = name,
        Price = price,
        Color = rgb(raw.Color, `pet {id} Color`, { 120, 200, 255 }),
        EyeColor = rgb(raw.EyeColor, `pet {id} EyeColor`, { 255, 255, 255 }),
        Size = positive(raw.Size, `pet {id} Size`, 2.0),
    }
end

function CatalogNormalise.normalise(config: any): { Pet }
    local rawList: any = nil
    if type(config) == "table" and type(config.Pets) == "table" then
        if type(config.Pets.Catalog) == "table" then
            rawList = config.Pets.Catalog
        elseif type(config.Pets.List) == "table" then
            rawList = config.Pets.List
        elseif #config.Pets > 0 then
            rawList = config.Pets
        end
    end

    local source = if rawList ~= nil then rawList else CatalogDefaults
    local result: { Pet } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        local pet = normalisePet(entry)
        if seen[pet.Id] then
            error(`duplicate pet id: {pet.Id}`, 2)
        end
        seen[pet.Id] = true
        table.insert(result, pet)
    end
    return result
end

return CatalogNormalise
