--!strict
-- Run headless: luau tests/capabilities/FeedbackPanel.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Panel = require("../../src/framework/capabilities/Feedback/shared/Panel")

-- Defaults when nothing is configured.
local empty = Panel.normalise(nil)
Assert.equal(empty.Title, "GAME", "title defaults")
Assert.equal(#empty.Rows, 0, "no rows by default")

-- Rows get their defaults, and the configured values win.
local spec = Panel.normalise({
    Title = "ORB RUSH",
    Rows = {
        { Id = "coins", Label = "coins", Color = { 255, 214, 92 }, Size = 22 },
        { Id = "orbs" },
    },
})
Assert.equal(spec.Title, "ORB RUSH", "configured title wins")
Assert.equal(spec.Rows[1].Size, 22, "configured size wins")
Assert.equal(spec.Rows[1].Color[2], 214, "configured colour wins")
Assert.equal(spec.Rows[2].Label, "orbs", "label defaults to the id")
Assert.equal(spec.Rows[2].Size, 18, "size defaults")

-- Invalid input is rejected instead of building a broken HUD.
local function rejects(value: any): boolean
    local ok = pcall(function()
        Panel.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Rows = { { Label = "no id" } } }), "a row without an id is rejected")
Assert.isTrue(rejects({ Rows = { { Id = "a" }, { Id = "a" } } }), "duplicate row ids are rejected")
Assert.isTrue(rejects({ Rows = { { Id = "a", Color = { 1, 2 } } } }), "a colour needs three channels")
Assert.isTrue(rejects({ Rows = { { Id = "a", Color = { "r", "g", "b" } } } }), "colour channels must be numbers")
Assert.isTrue(rejects({ Rows = { { Id = "a", Color = { 0, 0, 999 } } } }), "colour channels must be 0..255")
Assert.isTrue(rejects({ Rows = "nope" }), "Rows must be a list")
Assert.isTrue(rejects({ Title = "" }), "an empty title is rejected")

print("Feedback/Panel tests passed")
