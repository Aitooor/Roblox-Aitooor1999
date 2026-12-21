--!strict
local Eggs = require("../../src/games/grow-brainrot-egg/shared/Eggs")
local list = Eggs.list()
for slot = 0, #list * 2 do
    for i, egg in list do
        local price, seconds = Eggs.quote(egg, slot * 1800)
        local lastPrice, lastSeconds = Eggs.quote(egg, slot * 1800 + 1799.99)
        assert(lastPrice == price)
        if i == slot % #list + 1 then
            assert(price * 5 == egg.cost * 4)
            assert(seconds == 1800 and lastSeconds == 1)
        else
            assert(price == egg.cost and seconds == 0 and lastSeconds == 0)
        end
    end
end
