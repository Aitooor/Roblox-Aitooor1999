--!strict
-- The player profile: its shape, its version and its migration. Pure, so a stale
-- save on disk can be exercised headlessly instead of discovered in production.

local Schema = {}

Schema.VERSION = 2

export type Profile = {
    schemaVersion: number,
    coins: number,
    orbs: number,
    stats: { [string]: number },
    rewards: { [string]: boolean },
}

local function counter(value: any): number
    if type(value) ~= "number" or value ~= value or value < 0 then
        return 0
    end
    return math.floor(value)
end

local function stats(value: any): { [string]: number }
    local result: { [string]: number } = {}
    if type(value) ~= "table" then
        return result
    end
    for key, entry in pairs(value) do
        if type(key) == "string" then
            result[key] = counter(entry)
        end
    end
    return result
end

local function rewards(value: any): { [string]: boolean }
    local result: { [string]: boolean } = {}
    if type(value) ~= "table" then
        return result
    end
    for key, entry in pairs(value) do
        if type(key) == "string" and entry == true then
            result[key] = true
        end
    end
    return result
end

function Schema.empty(): Profile
    return { schemaVersion = Schema.VERSION, coins = 0, orbs = 0, stats = {}, rewards = {} }
end

-- Loads anything that came from the store: a legacy v1 profile ({ coins, orbs }),
-- a current one, or garbage. It never fails and never returns nil.
function Schema.migrate(raw: any): Profile
    if type(raw) ~= "table" then
        return Schema.empty()
    end
    return {
        schemaVersion = Schema.VERSION,
        coins = counter(raw.coins),
        orbs = counter(raw.orbs),
        stats = stats(raw.stats),
        rewards = rewards(raw.rewards),
    }
end

-- Applies a validated patch: whole, non-negative, finite numbers only. Unknown
-- named counters land in `stats`, so a typo cannot silently write to nowhere.
function Schema.patch(profile: Profile, patch: { [string]: number }): Profile
    if type(patch) ~= "table" then
        error("a patch must be a table", 2)
    end
    local updated: Profile = {
        schemaVersion = profile.schemaVersion,
        coins = profile.coins,
        orbs = profile.orbs,
        stats = table.clone(profile.stats),
        rewards = table.clone(profile.rewards),
    }
    for key, amount in pairs(patch) do
        if type(amount) ~= "number" or amount ~= amount or amount < 0 or amount % 1 ~= 0 then
            error(`{tostring(key)} must be a whole, non-negative number`, 2)
        end
        if key == "coins" then
            updated.coins = amount
        elseif key == "orbs" then
            updated.orbs = amount
        elseif type(key) == "string" then
            updated.stats[key] = amount
        else
            error("a patch key must be a string", 2)
        end
    end
    return updated
end

function Schema.hasReward(profile: Profile, id: string): boolean
    return profile.rewards[id] == true
end

function Schema.markReward(profile: Profile, id: string): Profile
    local updated = table.clone(profile)
    updated.rewards = table.clone(profile.rewards)
    updated.rewards[id] = true
    return updated
end

return Schema
