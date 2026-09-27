--!strict
-- The player profile: its shape, its version and its migration. Pure, so a stale
-- save on disk can be exercised headlessly instead of discovered in production.
--
-- Two namespaces, kept apart on purpose: `coins` is the economy's own field, and
-- every other counter lives in `stats`. A counter may not be called "coins".

local Schema = {}

Schema.VERSION = 3

export type Profile = {
    schemaVersion: number,
    coins: number,
    stats: { [string]: number },
    rewards: { [string]: boolean },
}

local RESERVED = "coins"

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
        if type(key) == "string" and key ~= RESERVED then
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

local function whole(value: any, label: string): number
    if type(value) ~= "number" or value ~= value or value < 0 or value % 1 ~= 0 then
        error(`{label} must be a whole, non-negative number`, 3)
    end
    return value
end

function Schema.empty(): Profile
    return { schemaVersion = Schema.VERSION, coins = 0, stats = {}, rewards = {} }
end

-- Loads anything that came from the store: a legacy v1 profile ({ coins, orbs }),
-- a current one, or garbage. It never fails and never returns nil. A legacy orb
-- total becomes the "orbs" counter, which is where counters belong.
function Schema.migrate(raw: any): Profile
    if type(raw) ~= "table" then
        return Schema.empty()
    end
    local migrated: Profile = {
        schemaVersion = Schema.VERSION,
        coins = counter(raw.coins),
        stats = stats(raw.stats),
        rewards = rewards(raw.rewards),
    }
    if migrated.stats.orbs == nil and type(raw.orbs) == "number" then
        migrated.stats.orbs = counter(raw.orbs)
    end
    return migrated
end

function Schema.withCoins(profile: Profile, coins: number): Profile
    local updated = table.clone(profile)
    updated.coins = whole(coins, "coins")
    return updated
end

-- Writes a named counter. The economy's own field is off limits, so a counter can
-- never silently collide with the balance.
function Schema.withCounter(profile: Profile, counter_: string, value: number): Profile
    if type(counter_) ~= "string" or counter_ == "" then
        error("a counter needs a name", 2)
    end
    if counter_ == RESERVED then
        error(`"{RESERVED}" is the balance, not a counter`, 2)
    end
    local updated = table.clone(profile)
    updated.stats = table.clone(profile.stats)
    updated.stats[counter_] = whole(value, counter_)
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
