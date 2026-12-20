--!strict
-- Pure zone presence check and vote tallying helpers (no Roblox APIs).

local VoteMath = {}

function VoteMath.insideZone(pos: any, anchor: any, maxHorizontal: number, maxVertical: number): boolean
    local dx = pos.X - anchor.X
    local dy = pos.Y - anchor.Y
    local dz = pos.Z - anchor.Z
    return math.abs(dy) < maxVertical and math.sqrt(dx * dx + dz * dz) <= maxHorizontal
end

function VoteMath.tally(votes: { number }, defaultChoice: number?): number
    local winner = defaultChoice or 1
    local best = 0
    for choice, count in ipairs(votes) do
        if count > best then
            winner = choice
            best = count
        end
    end
    return winner
end

function VoteMath.validChoice(id: any, optionCount: number): boolean
    return type(id) == "number" and id % 1 == 0 and id >= 1 and id <= optionCount
end

-- A missing decision is pending, while false explicitly returns to the lobby.
function VoteMath.replayGroup<K, V>(players: { [K]: V }, votes: { [K]: boolean }, expired: boolean): { K }?
    local group: { K } = {}
    for player in players do
        if votes[player] == nil and not expired then
            return nil
        elseif votes[player] then
            table.insert(group, player)
        end
    end
    return group
end

return VoteMath
