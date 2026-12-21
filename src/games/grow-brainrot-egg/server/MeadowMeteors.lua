--!strict
-- Spawns open-world Meadow Meteors on the North Combat Island (MapAnchors.MeadowCenter) grounded on Terrain.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local Events = require(script.Parent.RetentionEvents)

local rng = Random.new()

local function groundY(x: number, z: number, fallback: number): number
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(Vector3.new(x, 60, z), Vector3.new(0, -120, 0), rp)
    return if hit then hit.Position.Y else fallback
end

return function(idx: number): (BasePart, any)
    local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace
    local folder = world:FindFirstChild("MeadowMeteors") or Instance.new("Folder")
    folder.Name, folder.Parent = "MeadowMeteors", world
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local mc = if anchors then anchors:FindFirstChild("MeadowCenter") else nil
    local base = if mc and mc:IsA("BasePart") then mc.Position else Vector3.new(0, 6.2, -124)
    local ang = ((idx - 1) / 6) * math.pi * 2 + 0.52
    local x, z = base.X + math.cos(ang) * 32, base.Z - 18 + math.sin(ang) * 26
    local pos = Vector3.new(x, groundY(x, z, base.Y) + 2.1, z)
    local mut = Mutations.roll(function()
        return rng:NextNumber()
    end, 1, Events.currentBonus())
    local part = Instance.new("Part")
    part.Name, part.Shape, part.Size = "MeadowMeteor_" .. tostring(idx), Enum.PartType.Ball, Vector3.one * 4.4
    part.Position, part.Anchored, part.Color = pos, true, Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    part.Material = Enum.Material.Neon
    part:SetAttribute("IsMeteor", true)
    part.Parent = folder
    local maxHp = math.floor(25 * mut.mult)
    return part, { hp = maxHp, maxHp = maxHp, mutId = mut.id, plot = nil, isBoss = false, isMeadow = true, idx = idx }
end
