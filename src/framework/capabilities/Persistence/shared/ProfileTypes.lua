--!strict
-- Core profile shape, schema version and reserved field constants.

local ProfileTypes = {}

ProfileTypes.VERSION = 3
ProfileTypes.RESERVED = "coins"

export type Profile = {
    schemaVersion: number,
    coins: number,
    stats: { [string]: number },
    rewards: { [string]: boolean },
}

function ProfileTypes.empty(): Profile
    return { schemaVersion = ProfileTypes.VERSION, coins = 0, stats = {}, rewards = {} }
end

return ProfileTypes
