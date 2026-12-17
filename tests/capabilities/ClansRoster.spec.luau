--!strict
-- Run headless: luau tests/capabilities/ClansRoster.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Roster = require("../../src/framework/capabilities/Clans/shared/Roster")

-- Default groups.
local groups = Roster.defaultGroups()
Assert.equal(#groups, 4, "defaultGroups returns 4 clans")
Assert.isTrue(Roster.hasGroup(groups, "crimson"), "hasGroup finds crimson")
Assert.isTrue(not Roster.hasGroup(groups, "unknown"), "hasGroup rejects unknown")

-- Pure joinGroup / leaveGroup / groupCounts.
local m0: Roster.Members = {}
local m1 = Roster.joinGroup(m0, "101", "crimson")
Assert.equal(m0["101"], nil, "joinGroup does not mutate input")
Assert.equal(m1["101"], "crimson", "joinGroup assigns player to crimson")

local m2 = Roster.joinGroup(m1, "102", "azure")
local m3 = Roster.joinGroup(m2, "103", "crimson")
local counts = Roster.groupCounts(m3, groups)
Assert.equal(counts.crimson, 2, "crimson has 2 members")
Assert.equal(counts.azure, 1, "azure has 1 member")
Assert.equal(counts.verdant, 0, "verdant has 0 members")

-- Switching groups updates counts without mutating prior table.
local m4 = Roster.joinGroup(m3, "101", "verdant")
Assert.equal(m3["101"], "crimson", "switching does not mutate prior table")
local switchedCounts = Roster.groupCounts(m4, groups)
Assert.equal(switchedCounts.crimson, 1, "crimson drops to 1")
Assert.equal(switchedCounts.verdant, 1, "verdant rises to 1")

-- Leaving removes player from roster.
local m5 = Roster.leaveGroup(m4, "101")
Assert.equal(m5["101"], nil, "leaveGroup removes player")
Assert.equal(Roster.groupCounts(m5, groups).verdant, 0, "verdant drops to 0")

-- Custom config groups.
local custom = Roster.groupsOf({
    Clans = {
        Groups = {
            { Id = "alpha", Name = "Alpha" },
            { Id = "beta", Name = "Beta" },
        },
    },
})
Assert.equal(#custom, 2, "custom config groups respected")
Assert.equal(custom[1].Name, "Alpha", "custom group name preserved")

-- Validation rejects invalid playerId / groupId.
local function rejects(fn: () -> ()): boolean
    local ok = pcall(fn)
    return not ok
end

Assert.isTrue(
    rejects(function()
        Roster.joinGroup(m0, "", "crimson")
    end),
    "empty playerId rejected"
)
Assert.isTrue(
    rejects(function()
        Roster.joinGroup(m0, "101", "")
    end),
    "empty groupId rejected"
)
Assert.isTrue(
    rejects(function()
        Roster.leaveGroup(m0, "")
    end),
    "empty playerId on leave rejected"
)

print("Clans/Roster tests passed")
