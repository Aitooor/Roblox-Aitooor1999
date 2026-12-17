--!strict
-- Living-player queries.

local PlayersService = game:GetService("Players")

local Types = require(script.Parent.Types)

local PlayerQuery = {}

function PlayerQuery.living(): { Types.Entry }
    local list: { Types.Entry } = {}
    for _, player in ipairs(PlayersService:GetPlayers()) do
        local char = player.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
        local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
        if root and root:IsA("BasePart") and hum and hum.Health > 0 then
            table.insert(list, { player = player, root = root, hum = hum })
        end
    end
    return list
end

function PlayerQuery.nearest(list: { Types.Entry }, pos: Vector3): (Types.Entry?, number)
    local best: Types.Entry? = nil
    local bestDist = math.huge
    for _, entry in ipairs(list) do
        local dist = (entry.root.Position - pos).Magnitude
        if dist < bestDist then
            bestDist = dist
            best = entry
        end
    end
    return best, bestDist
end

return PlayerQuery
