--!strict
-- Spawns open-world Meadow Meteors on the sunny main island for instant kid-friendly smashing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local Events = require(script.Parent.RetentionEvents)

local rng = Random.new()

return function(idx: number): (BasePart, any)
    local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace
    local folder = world:FindFirstChild("MeadowMeteors") or Instance.new("Folder")
    folder.Name, folder.Parent = "MeadowMeteors", world
    local ang = ((idx - 1) / 6) * math.pi * 2 + 0.45
    local pos = Vector3.new(math.cos(ang) * 28, 3.2, math.sin(ang) * 28)
    local mut = Mutations.roll(function()
        return rng:NextNumber()
    end, 1, Events.currentBonus())
    local part = Instance.new("Part")
    part.Name, part.Shape, part.Size = "MeadowMeteor_" .. tostring(idx), Enum.PartType.Ball, Vector3.one * 4.2
    part.Position, part.Anchored, part.Color = pos, true, Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    part.Material = Enum.Material.SmoothPlastic
    part:SetAttribute("IsMeteor", true)
    part.Parent = folder
    local maxHp = math.floor(25 * mut.mult)
    return part, { hp = maxHp, maxHp = maxHp, mutId = mut.id, plot = nil, isBoss = false, isMeadow = true, idx = idx }
end
