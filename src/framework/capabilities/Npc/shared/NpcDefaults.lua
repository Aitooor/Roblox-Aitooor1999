--!strict
-- Default NPC specifications, default spawn position, and safe cloning helpers.

export type NpcSpec = {
    Id: string,
    Name: string,
    Role: string,
    Position: { number },
    OpenTab: string?,
    Greeting: string,
}

local NpcDefaults = {}

NpcDefaults.DEFAULT_POSITION = { 14, 4, 14 }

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

function NpcDefaults.clone(npc: NpcSpec): NpcSpec
    return {
        Id = npc.Id,
        Name = npc.Name,
        Role = npc.Role,
        Position = table.clone(npc.Position),
        OpenTab = npc.OpenTab,
        Greeting = npc.Greeting,
    }
end

function NpcDefaults.all(): { NpcSpec }
    local out: { NpcSpec } = {}
    for _, npc in ipairs(DEFAULTS) do
        table.insert(out, NpcDefaults.clone(npc))
    end
    return out
end

return NpcDefaults
