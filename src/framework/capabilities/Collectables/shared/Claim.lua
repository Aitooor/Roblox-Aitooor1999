--!strict
-- Pure pickup rule: may this player take this collectable, from here? The server
-- applies it, so a faked prompt cannot become free coins. Pure, so the rule that
-- protects the economy is the one under test.

local Claim = {}

export type State = {
    active: boolean,
    X: number,
    Y: number,
    Z: number,
}

export type Position = {
    X: number,
    Y: number,
    Z: number,
}

-- A collectable can be taken when it is live and the player is within reach.
function Claim.canTake(state: State, position: Position, reach: number): boolean
    if type(state) ~= "table" or type(state.active) ~= "boolean" then
        error("a collectable state must say whether it is active", 2)
    end
    if type(position) ~= "table" then
        error("a player position is required", 2)
    end
    if type(reach) ~= "number" or reach <= 0 then
        error("reach must be a positive number", 2)
    end
    if not state.active then
        return false
    end
    local dx = position.X - state.X
    local dy = position.Y - state.Y
    local dz = position.Z - state.Z
    return dx * dx + dy * dy + dz * dz <= reach * reach
end

return Claim
