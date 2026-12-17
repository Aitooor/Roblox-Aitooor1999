--!strict
-- Pure NPC dialog and config validation: normalises configured NPCs, validates
-- required fields, and formats greetings without touching Roblox instances.

local Dialog = {}

export type NpcSpec = {
    Id: string,
    Name: string,
    Role: string,
    Position: { number },
    OpenTab: string?,
    Greeting: string,
}

local DEFAULT_POSITION = { 14, 4, 14 }

local DEFAULTS: { NpcSpec } = {
    {
        Id = "guide",
        Name = "Guide",
        Role = "Merchant",
        Position = { 14, 4, 14 },
        OpenTab = "shop",
        Greeting = "Welcome! Check the menu for upgrades and quests.",
    },
}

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
        return table.clone(DEFAULT_POSITION)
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

local function cloneNpc(npc: NpcSpec): NpcSpec
    return {
        Id = npc.Id,
        Name = npc.Name,
        Role = npc.Role,
        Position = table.clone(npc.Position),
        OpenTab = npc.OpenTab,
        Greeting = npc.Greeting,
    }
end

function Dialog.validate(raw: any): NpcSpec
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

function Dialog.normalise(config: any): { NpcSpec }
    local rawNpc = if type(config) == "table" then config.Npc else nil
    if rawNpc == nil then
        local out: { NpcSpec } = {}
        for _, npc in ipairs(DEFAULTS) do
            table.insert(out, cloneNpc(npc))
        end
        return out
    end

    if type(rawNpc) ~= "table" then
        error("Config.Npc must be a table", 2)
    end

    local entries: { any }
    if rawNpc.Npcs ~= nil then
        if type(rawNpc.Npcs) ~= "table" then
            error("Config.Npc.Npcs must be a table", 2)
        end
        entries = rawNpc.Npcs
    elseif #rawNpc > 0 or next(rawNpc) == nil then
        entries = rawNpc
    else
        error("Config.Npc must be a list of NPCs or contain Npcs", 2)
    end

    local result: { NpcSpec } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(entries) do
        local npc = Dialog.validate(raw)
        if seen[npc.Id] then
            error(`duplicate NPC Id "{npc.Id}"`, 2)
        end
        seen[npc.Id] = true
        table.insert(result, npc)
    end
    return result
end

function Dialog.findById(list: { NpcSpec }, id: string): NpcSpec?
    for _, npc in ipairs(list) do
        if npc.Id == id then
            return npc
        end
    end
    return nil
end

function Dialog.greetingFor(npc: NpcSpec): string
    return `{npc.Name}: {npc.Greeting}`
end

return Dialog
