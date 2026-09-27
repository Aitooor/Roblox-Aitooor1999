--!strict
-- Run headless: luau tests/platform/Remotes.spec.luau
-- The shared half of the remotes must load with no Roblox API (purity gate).

local Assert = require("../../src/test/testkit/Assert")
local Remotes = require("../../src/framework/platform/shared/Remotes")

local definition = Remotes.define({ Folder = "Demo", Events = { "A" }, Functions = { "B" } })
Assert.equal(definition.Folder, "Demo", "folder kept")

local function rejects(candidate: any): boolean
    local ok = pcall(function()
        Remotes.define(candidate)
    end)
    return not ok
end

Assert.isTrue(rejects({ Folder = "", Events = {}, Functions = {} }), "empty folder rejected")
Assert.isTrue(rejects({ Folder = "D", Events = { "A", "A" }, Functions = {} }), "duplicate event rejected")
Assert.isTrue(rejects({ Folder = "D", Events = { "A" }, Functions = { "A" } }), "name used by both rejected")

print("platform/Remotes tests passed")
