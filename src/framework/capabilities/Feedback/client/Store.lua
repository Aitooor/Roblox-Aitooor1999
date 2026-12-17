--!strict
-- Holds the single live HUD state.

local Types = require(script.Parent.Types)

local Store = {}

local current: Types.State? = nil

function Store.get(): Types.State?
    return current
end

function Store.set(value: Types.State?)
    current = value
end

return Store
