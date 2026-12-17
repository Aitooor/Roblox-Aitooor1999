--!strict
-- Signals published to whatever wants to live in the world.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Events = {}

-- Fired with the plan, so a listener never has to recompute it.
Events.built = Signal.new()
Events.removed = Signal.new()

-- Tells listeners a chunk is ready. Called *outside* any pcall, so a subscriber
-- that throws can never turn a successful build into an untracked, retried one.
function Events.publish(cx: number, cz: number, platforms: { Layout.Platform })
    Events.built:fire(cx, cz, platforms)
end

return Events
