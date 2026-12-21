--!strict
local Season = require("../../src/games/grow-brainrot-egg/shared/Season")
local Eggs = require("../../src/games/grow-brainrot-egg/shared/Eggs")
local p: any = { passXp = 1, seasonClaims = {}, eggs = {}, ownedAvatars = {} }
assert(not Season.claim(p, 1, false))
for i = 1, 20 do
    Season.upgrade(p, "skip_pass_tier")
    assert(p.passXp == i * 10 + 1)
    assert(not Season.claim(p, i, true))
    assert(Season.claim(p, i, false))
    assert(not Season.claim(p, i, false))
end
Season.upgrade(p, "season_pass_premium")
assert(p.ownedAvatars[7])
for i = 1, 20 do
    assert(Season.claim(p, i, true))
    assert(not Season.claim(p, i, true))
end
for _, bad in { 0, -1, 21, 0.5, math.huge, 0 / 0, "1" } do
    assert(not Season.claim(p, bad, true))
end
assert(not Season.claim(p, 1, "false"))
for k in p.eggs do
    assert(Eggs.byId(k))
end
assert(p.eggs.secret_glitch_egg == 4 and p.eggs.neon_egg == 4)
Season.upgrade(p, "skip_pass_tier")
assert(p.eggs.secret_glitch_egg == 5)
print("Egg season OK")
