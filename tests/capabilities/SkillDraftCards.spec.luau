--!strict
-- Run headless: luau tests/capabilities/SkillDraftCards.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Cards = require("../../src/framework/capabilities/SkillDraft/shared/Cards")

Assert.isTrue(#Cards.CATALOG >= 3, "catalog has at least 3 cards")
Assert.isTrue(Cards.find("Multishot") ~= nil, "finds known card")
Assert.isTrue(Cards.find("DoesNotExist") == nil, "returns nil for unknown card")

local rolled = Cards.roll(3, function()
    return 0.2
end)
Assert.equal(#rolled, 3, "rolls 3 cards")
Assert.isTrue(rolled[1].Id ~= rolled[2].Id and rolled[2].Id ~= rolled[3].Id, "cards are distinct")

local okBad = pcall(function()
    Cards.roll(0)
end)
Assert.isTrue(not okBad, "rejects 0 count")

print("SkillDraft/Cards tests passed")
