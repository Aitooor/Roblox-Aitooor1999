--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chunks = require(ReplicatedStorage.Framework.Capability.Worldgen.Chunks)
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local HELPERS: Layout.Helpers = { hash = Util.hash, rng = Util.rng, key = Chunks.key }

return HELPERS
