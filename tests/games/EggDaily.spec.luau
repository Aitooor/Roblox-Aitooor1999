--!strict
local daily = require("../../src/games/grow-brainrot-egg/shared/Daily")
local redeem = require("../../src/games/grow-brainrot-egg/server/EventCodes")
local p: any = { dailyDay = -1, dailyIndex = 0, freeSpins = 0, eggs = {}, codes = {} }
for day = 1, 7 do
    local now = day * 86400
    assert(daily.claim(p, now))
    assert(p.dailyIndex == day)
    assert(not daily.claim(p, now + 86399))
end
assert(p.freeSpins == 21 and p.eggs.secret_glitch_egg == 1)
assert(daily.claim(p, 8 * 86400) and p.dailyIndex == 1)
assert(daily.claim(p, 9 * 86400) and p.dailyIndex == 2)
assert(daily.claim(p, 11 * 86400) and p.dailyIndex == 1)
assert(not daily.claim(p, 10 * 86400))
assert(not redeem(p, {}, 1))
assert(not redeem(p, "invalid", 1))
assert(redeem(p, " meteor ", 1))
assert(not redeem(p, "METEOR", 2) and p.freeSpins == 27)
assert(redeem(p, " release ", 3) and p.freeSpins == 30)
assert(not redeem(p, "RELEASE", 4) and p.freeSpins == 30)
print("Egg daily OK")
