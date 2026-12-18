--!strict
-- Reads and validates the configured tycoon blueprint.

local Defaults = require("./Defaults")
local Types = require("./Types")
local Validation = require("./Validation")

local Catalog = {}

local function normalisePad(raw: any): Types.Pad
    if type(raw) ~= "table" then
        error("pad entry must be a table", 3)
    end
    local id = Validation.nonEmpty(raw.Id, "pad Id")
    local name = if raw.Name ~= nil then Validation.nonEmpty(raw.Name, `pad {id} Name`) else id
    local cost = Validation.whole(if raw.Cost == nil then 50 else raw.Cost, `pad {id} Cost`, 0)
    local income =
        Validation.nonNegative(if raw.IncomePerSec == nil then 0 else raw.IncomePerSec, `pad {id} IncomePerSec`)
    local depends = Validation.stringList(raw.Depends, `pad {id} Depends`)
    return {
        Id = id,
        Name = name,
        Cost = cost,
        Depends = depends,
        IncomePerSec = income,
        Position = Validation.vec3(raw.Position, `pad {id} Position`, { 0, 1, -12 }),
        Color = Validation.rgb(raw.Color, `pad {id} Color`, { 80, 220, 140 }),
    }
end

function Catalog.normalise(config: any): { Types.Pad }
    local rawList: any = nil
    if type(config) == "table" and type(config.Tycoon) == "table" then
        if type(config.Tycoon.Pads) == "table" then
            rawList = config.Tycoon.Pads
        elseif type(config.Tycoon.Blueprint) == "table" then
            rawList = config.Tycoon.Blueprint
        elseif #config.Tycoon > 0 then
            rawList = config.Tycoon
        end
    end

    local source = if rawList ~= nil then rawList else Defaults.pads()
    local result: { Types.Pad } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        local pad = normalisePad(entry)
        if seen[pad.Id] then
            error(`duplicate pad id: {pad.Id}`, 3)
        end
        seen[pad.Id] = true
        table.insert(result, pad)
    end

    for _, pad in ipairs(result) do
        for _, dep in ipairs(pad.Depends) do
            if dep == pad.Id then
                error(`pad {pad.Id} cannot depend on itself`, 3)
            end
            if not seen[dep] then
                error(`pad {pad.Id} depends on unknown pad: {dep}`, 3)
            end
        end
    end

    return result
end

return Catalog
