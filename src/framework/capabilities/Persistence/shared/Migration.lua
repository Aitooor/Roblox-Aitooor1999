--!strict
-- Pure profile migration and sanitization for untrusted or legacy store payloads.

local ProfileTypes = require("./ProfileTypes")

type Profile = ProfileTypes.Profile

local Migration = {}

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
        if type(key) == "string" and key ~= ProfileTypes.RESERVED then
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

-- Loads anything that came from the store: a legacy v1 profile ({ coins, orbs }),
-- a current one, or garbage. It never fails and never returns nil. A legacy orb
-- total becomes the "orbs" counter, which is where counters belong.
function Migration.migrate(raw: any): Profile
    if type(raw) ~= "table" then
        return ProfileTypes.empty()
    end
    local migrated: Profile = {
        schemaVersion = ProfileTypes.VERSION,
        coins = counter(raw.coins),
        stats = stats(raw.stats),
        rewards = rewards(raw.rewards),
    }
    if migrated.stats.orbs == nil and type(raw.orbs) == "number" then
        migrated.stats.orbs = counter(raw.orbs)
    end
    return migrated
end

return Migration
