--!strict
-- Run headless: luau tests/capabilities/UiTheme.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Theme = require("../../src/framework/capabilities/Ui/shared/Theme")

-- A game that says nothing still gets a screen: the defaults must stand on their own.
local plain = Theme.normalise(nil)
Assert.equal(plain.Title, "MENU", "there is a default title")
Assert.equal(#plain.Background, 3, "and channels come as triples")
Assert.isTrue(plain.RowHeight >= 44, "a row is never smaller than a touch target")

-- A game tunes the look, and only what it names changes.
local tuned = Theme.normalise({ Ui = { Title = "SHOP", Accent = { 255, 120, 220 }, RowHeight = 60 } })
Assert.equal(tuned.Title, "SHOP", "the title is overridden")
Assert.equal(tuned.Accent[1], 255, "so is the accent")
Assert.equal(tuned.RowHeight, 60, "and the row height")
Assert.equal(tuned.TextSize, plain.TextSize, "everything else stays default")

-- A typo is an error, not a silent no-op: a colour that does nothing is a bug you find in a screenshot.
local function refuses(config: any): boolean
    local ok = pcall(function()
        Theme.normalise(config)
    end)
    return not ok
end

Assert.isTrue(refuses({ Ui = { Colour = { 1, 2, 3 } } }), "an unknown setting is refused")
Assert.isTrue(refuses({ Ui = { Accent = { 1, 2 } } }), "two channels are not a colour")
Assert.isTrue(refuses({ Ui = { Accent = { 1, 2, 300 } } }), "and a channel above 255 is not one")
Assert.isTrue(refuses({ Ui = { RowHeight = 10 } }), "a row too small to tap is refused")
Assert.isTrue(refuses({ Ui = { Title = "" } }), "an empty title is refused")

-- The defaults are copied, so one game's screen can never write into another's.
local first = Theme.normalise(nil)
first.Accent[1] = 0
Assert.equal(Theme.normalise(nil).Accent[1], 120, "the defaults are not shared between calls")

print("Ui/Theme tests passed")
