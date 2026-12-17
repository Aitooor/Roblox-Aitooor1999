--!strict
-- Run headless: luau tests/capabilities/NpcDialog.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Dialog = require("../../src/framework/capabilities/Npc/shared/Dialog")

local function refuses(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

-- Default config still provides a valid NPC so a game can enable Npc without extra boilerplate.
local defaults = Dialog.normalise(nil)
Assert.isTrue(#defaults >= 1, "nil config provides at least one default NPC")
Assert.equal(defaults[1].Id, "guide", "default NPC Id is guide")
Assert.equal(#defaults[1].Position, 3, "default NPC Position has 3 coordinates")

-- Custom NPC list via Config.Npc array.
local custom = Dialog.normalise({
    Npc = {
        {
            Id = "shopkeeper",
            Name = "Merchant Kira",
            Role = "Upgrades",
            Position = { 14, 4, 14 },
            OpenTab = "shop",
            Greeting = "Gear up before the next wave!",
        },
        {
            Id = "quest_master",
            Name = "Elder Rowan",
            Role = "Quests",
            Position = { -12, 4, 8 },
            Greeting = "Complete tasks for bonus coins.",
        },
    },
})

Assert.equal(#custom, 2, "two custom NPCs are normalised")
Assert.equal(custom[1].Name, "Merchant Kira", "Name is preserved")
Assert.equal(custom[1].OpenTab, "shop", "OpenTab is preserved")
Assert.equal(custom[2].OpenTab, nil, "OpenTab is optional")
Assert.equal(Dialog.greetingFor(custom[1]), "Merchant Kira: Gear up before the next wave!", "greeting formats cleanly")

-- Wrapper form Config.Npc = { Npcs = { ... } } is also accepted.
local wrapped = Dialog.normalise({
    Npc = {
        Npcs = {
            {
                Id = "smith",
                Name = "Blacksmith",
                Role = "Crafter",
                Position = { 0, 4, 20 },
                OpenTab = "shop",
                Greeting = "Stronger blades await!",
            },
        },
    },
})
Assert.equal(#wrapped, 1, "wrapped Npcs table is accepted")
local found = Dialog.findById(wrapped, "smith")
Assert.isTrue(found ~= nil, "findById locates NPC")
if found then
    Assert.equal(found.Name, "Blacksmith", "findById returns matching NPC")
end
Assert.equal(Dialog.findById(wrapped, "missing"), nil, "findById returns nil when missing")

-- Invalid configs are refused rather than silently misbehaving.
Assert.isTrue(
    refuses(function()
        Dialog.normalise({ Npc = "invalid" })
    end),
    "non-table Config.Npc is refused"
)
Assert.isTrue(
    refuses(function()
        Dialog.normalise({ Npc = { { Id = "" } } })
    end),
    "empty NPC Id is refused"
)
Assert.isTrue(
    refuses(function()
        Dialog.normalise({ Npc = { { Id = "a", Position = { 1, 2 } } } })
    end),
    "2-element Position is refused"
)
Assert.isTrue(
    refuses(function()
        Dialog.normalise({ Npc = { { Id = "a", Greeting = "" } } })
    end),
    "empty Greeting is refused"
)
Assert.isTrue(
    refuses(function()
        Dialog.normalise({ Npc = { { Id = "dup" }, { Id = "dup" } } })
    end),
    "duplicate NPC Ids are refused"
)

print("Npc/Dialog tests passed")
