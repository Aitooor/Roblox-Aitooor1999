--!strict
-- Pure NPC dialog and config validation facade: normalises configured NPCs,
-- validates required fields, and formats greetings without touching Roblox instances.

local NpcDefaults = require("./NpcDefaults")
local NpcValidator = require("./NpcValidator")

local Dialog = {}

export type NpcSpec = NpcDefaults.NpcSpec

Dialog.validate = NpcValidator.validate

local function extractEntries(rawNpc: any): { any }
    if type(rawNpc) ~= "table" then
        error("Config.Npc must be a table", 3)
    end

    if rawNpc.Npcs ~= nil then
        if type(rawNpc.Npcs) ~= "table" then
            error("Config.Npc.Npcs must be a table", 3)
        end
        return rawNpc.Npcs
    elseif #rawNpc > 0 or next(rawNpc) == nil then
        return rawNpc
    end

    error("Config.Npc must be a list of NPCs or contain Npcs", 3)
end

function Dialog.normalise(config: any): { NpcSpec }
    local rawNpc = if type(config) == "table" then config.Npc else nil
    if rawNpc == nil then
        return NpcDefaults.all()
    end

    local entries = extractEntries(rawNpc)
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
