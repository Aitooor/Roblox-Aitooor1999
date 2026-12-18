--!strict
-- The player profile: its shape, its version and its migration. Pure, so a stale
-- save on disk can be exercised headlessly instead of discovered in production.
--
-- Two namespaces, kept apart on purpose: `coins` is the economy's own field, and
-- every other counter lives in `stats`. A counter may not be called "coins".

local Migration = require("./Migration")
local Mutations = require("./Mutations")
local ProfileTypes = require("./ProfileTypes")

local Schema = {}

Schema.VERSION = ProfileTypes.VERSION

export type Profile = ProfileTypes.Profile

Schema.empty = ProfileTypes.empty
Schema.migrate = Migration.migrate
Schema.withCoins = Mutations.withCoins
Schema.withCounter = Mutations.withCounter
Schema.hasReward = Mutations.hasReward
Schema.markReward = Mutations.markReward

return Schema
