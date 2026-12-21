--!strict
local climates = require("../../src/games/grow-brainrot-egg/shared/Climates")
local seen = {}
for week = 0, 3 do
    local friday = (week * 7 + 1) * 86400
    local c, duration, featured = climates.at(friday)
    assert(featured and duration == 90 and c.mutBonus > 1)
    assert(not seen[c.id])
    seen[c.id] = true
    assert(climates.at(friday + 86400).id == c.id)
    assert(climates.at(friday + 172800).id == "clear")
    local _, left, special = climates.at(friday + 90)
    assert(not special and left == 90)
    local _, midnight = climates.at(friday - 0.25)
    assert(midnight == 0.25)
end
