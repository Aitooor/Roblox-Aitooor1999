--!strict
-- Pure validation of raw NPC configuration entries into typed NpcSpec records.

local NpcDefaults = require("./NpcDefaults")

export type NpcSpec = NpcDefaults.NpcSpec

local NpcValidator = {}

local function nonEmptyString(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 3)
    end
    return value
end

local function optionalString(value: any, label: string): string?
    if value == nil then
        return nil
    end
    return nonEmptyString(value, label)
end

local function positionTriple(value: any, label: string): { number }
    if value == nil then
        return table.clone(NpcDefaults.DEFAULT_POSITION)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be a 3-number table`, 3)
    end
    local out: { number } = {}
    for index = 1, 3 do
        local coord = value[index]
        if type(coord) ~= "number" or coord ~= coord or coord == math.huge or coord == -math.huge then
            error(`{label}[{index}] must be a finite number`, 3)
        end
        out[index] = coord
    end
    return out
end

function NpcValidator.validate(raw: any): NpcSpec
    if type(raw) ~= "table" then
        error("NPC entry must be a table", 2)
    end
    local id = nonEmptyString(raw.Id, "NPC Id")
    local name = if raw.Name ~= nil then nonEmptyString(raw.Name, `NPC {id} Name`) else id
    local role = if raw.Role ~= nil then nonEmptyString(raw.Role, `NPC {id} Role`) else "Guide"
    local position = positionTriple(raw.Position, `NPC {id} Position`)
    local openTab = optionalString(raw.OpenTab, `NPC {id} OpenTab`)
    local greeting = if raw.Greeting ~= nil
        then nonEmptyString(raw.Greeting, `NPC {id} Greeting`)
        else `Hello! I'm {name}.`

    return {
        Id = id,
        Name = name,
        Role = role,
        Position = position,
        OpenTab = openTab,
        Greeting = greeting,
    }
end

return NpcValidator
