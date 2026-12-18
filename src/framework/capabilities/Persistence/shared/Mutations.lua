--!strict
-- Immutable profile state transitions and validation helpers.

local ProfileTypes = require("./ProfileTypes")

type Profile = ProfileTypes.Profile

local Mutations = {}

local function whole(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 or value % 1 ~= 0 then
        error(`{label} must be a whole, non-negative number`, 3)
    end
    return value
end

function Mutations.withCoins(profile: Profile, coins: number): Profile
    local updated = table.clone(profile)
    updated.coins = whole(coins, "coins")
    return updated
end

-- Writes a named counter. The economy's own field is off limits, so a counter can
-- never silently collide with the balance.
function Mutations.withCounter(profile: Profile, counter_: string, value: number): Profile
    if type(counter_) ~= "string" or counter_ == "" then
        error("a counter needs a name", 2)
    end
    if counter_ == ProfileTypes.RESERVED then
        error(`"{ProfileTypes.RESERVED}" is the balance, not a counter`, 2)
    end
    local updated = table.clone(profile)
    updated.stats = table.clone(profile.stats)
    updated.stats[counter_] = whole(value, counter_)
    return updated
end

function Mutations.hasReward(profile: Profile, id: string): boolean
    return profile.rewards[id] == true
end

function Mutations.markReward(profile: Profile, id: string): Profile
    local updated = table.clone(profile)
    updated.rewards = table.clone(profile.rewards)
    updated.rewards[id] = true
    return updated
end

return Mutations
