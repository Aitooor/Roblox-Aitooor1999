--!strict
-- Run headless: luau tests/capabilities/VipChatTags.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Tags = require("../../src/framework/capabilities/VipChat/shared/Tags")

local rookie = Tags.resolve(0)
Assert.equal(rookie.Label, "ROOKIE", "0 resolves to ROOKIE")
Assert.equal(rookie.Color[1], 180, "ROOKIE red channel")

local stillRookie = Tags.resolve(9)
Assert.equal(stillRookie.Label, "ROOKIE", "9 stays ROOKIE before 10")

local warrior = Tags.resolve(10)
Assert.equal(warrior.Label, "WARRIOR", "10 resolves to WARRIOR")
Assert.equal(warrior.Color[2], 200, "WARRIOR green channel")

local midWarrior = Tags.resolve(49)
Assert.equal(midWarrior.Label, "WARRIOR", "49 stays WARRIOR before 50")

local legend = Tags.resolve(50)
Assert.equal(legend.Label, "LEGEND", "50 resolves to LEGEND")
Assert.equal(legend.Color[1], 255, "LEGEND red channel")

local highLegend = Tags.resolve(999)
Assert.equal(highLegend.Label, "LEGEND", "high values stay LEGEND")

-- Custom unsorted tiers still resolve the highest matching threshold.
local customTiers: { Tags.Tier } = {
    { Min = 100, Label = "MYTHIC", Color = { 220, 80, 255 } },
    { Min = 0, Label = "NOVICE", Color = { 160, 160, 160 } },
    { Min = 25, Label = "ELITE", Color = { 80, 220, 140 } },
}
Assert.equal(Tags.resolve(30, customTiers).Label, "ELITE", "unsorted custom tiers pick highest threshold <= value")
Assert.equal(Tags.resolve(120, customTiers).Label, "MYTHIC", "unsorted custom tiers pick MYTHIC at 120")

-- Config resolution uses defaults when omitted and reads custom Counter/Tiers when provided.
local defaultCfg = Tags.resolveConfig(nil)
Assert.equal(defaultCfg.Counter, Tags.DEFAULT_COUNTER, "default counter is used when config is nil")
Assert.equal(#defaultCfg.Tiers, 3, "default config has three tiers")

local customCfg = Tags.resolveConfig({
    VipChat = {
        Counter = "rebirths",
        Tiers = {
            { Min = 0, Label = "STARTER", Color = { 200, 200, 200 } },
            { Min = 5, Label = "PRO", Color = { 100, 255, 100 } },
        },
    },
})
Assert.equal(customCfg.Counter, "rebirths", "custom counter is preserved")
Assert.equal(#customCfg.Tiers, 2, "custom tiers are preserved")
Assert.equal(Tags.resolve(5, customCfg.Tiers).Label, "PRO", "resolved tag uses custom tiers")

print("VipChat/Tags tests passed")
