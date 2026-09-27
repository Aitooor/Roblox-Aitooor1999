--!strict
-- Run headless: luau tests/capabilities/UiMenu.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Menu = require("../../src/framework/capabilities/Ui/shared/Menu")

-- A row carries what the screen needs and nothing it has to work out.
local row = Menu.row({ Id = "speed", Label = "Speed", Value = "Level 3", Action = "buy", Enabled = true })
Assert.equal(row.Id, "speed", "the id survives")
Assert.equal(row.Action, "buy", "the action survives")
Assert.isTrue(row.Enabled, "and a row can be buyable")

-- What a row cannot do, it must not pretend to: an action-less row is never enabled, and an unknown
-- action is refused rather than drawn as a dead button.
Assert.isTrue(not Menu.row({ Id = "rank", Label = "Rank" }).Enabled, "no action means no press")
local function refuses(rowSpec: any): boolean
    local ok = pcall(function()
        Menu.row(rowSpec)
    end)
    return not ok
end

Assert.isTrue(refuses({ Id = "x", Action = "teleport" }), "an unknown action is refused")
Assert.isTrue(refuses({ Id = "" }), "an empty id is refused")
Assert.isTrue(refuses({ Id = "x", Value = 3 }), "a non-string value is refused")

-- The button label is the only thing the renderer knows about an action.
Assert.equal(Menu.BUTTONS.buy, "BUY", "a buy row says so")
Assert.equal(Menu.BUTTONS.claim, "CLAIM", "and a claim row says so")
Assert.equal(Menu.BUTTONS.none, "", "and a plain row has no button")

local spec = Menu.normalise({
    Title = "MENU",
    Tabs = {
        { Id = "shop", Label = "UPGRADES", Rows = { { Id = "speed", Action = "buy" } } },
        { Id = "daily", Label = "DAILY", Rows = { { Id = "day", Action = "claim" } } },
    },
})
Assert.equal(#spec.Tabs, 2, "both tabs are kept")
Assert.equal(Menu.tabOf(spec, "daily").Label, "DAILY", "and a tab can be found by id")
Assert.equal(Menu.tabOf(spec, "nope"), nil, "while an unknown id is nothing")

-- Duplicates are a bug in the caller, and a silent one if they are allowed through.
local function refusesSpec(value: any): boolean
    local ok = pcall(function()
        Menu.normalise(value)
    end)
    return not ok
end

Assert.isTrue(refusesSpec({ Tabs = { { Id = "shop" }, { Id = "shop" } } }), "two tabs with one id are refused")
Assert.isTrue(
    refusesSpec({ Tabs = { { Id = "shop", Rows = { { Id = "a" }, { Id = "a" } } } } }),
    "two rows with one id are refused"
)
Assert.equal(#Menu.normalise(nil).Tabs, 0, "no spec is an empty menu, not an error")

print("Ui/Menu tests passed")
