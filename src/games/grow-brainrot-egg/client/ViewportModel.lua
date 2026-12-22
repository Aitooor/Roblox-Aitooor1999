--!strict
-- Builds 3D preview models for ViewportPreview (SkinsR15, GameMeshes, or procedural fallback).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shared = ReplicatedStorage.Games.GrowBrainrotEgg
local buildPet = require(shared.SpeciesModel)
local pets = require(shared.Brainrots)

local function makePart(parent: Instance, sz: Vector3, c: Color3, shape: Enum.PartType?, cf: CFrame?): Part
    local p = Instance.new("Part")
    p.Size, p.Color, p.Anchored, p.Material = sz, c, true, Enum.Material.SmoothPlastic
    p.Shape, p.CFrame, p.Parent = shape or Enum.PartType.Block, cf or CFrame.new(), parent
    return p
end

return function(kind: string, id: any, color: Color3?): Model
    local icon = require(script.Parent.ActionIcons).build(kind)
    if icon then
        return icon
    end
    local col = color or Color3.fromRGB(168, 108, 255)
    if kind == "avatar" then
        local skins = ReplicatedStorage:FindFirstChild("SkinsR15")
        local src = if skins then skins:FindFirstChild(tostring(id)) else nil
        if src and src:IsA("Model") then
            return src:Clone()
        end
    end
    local meshMap: { [string]: string } = {
        egg = "BrainrotEgg",
        tool = "CosmicPickaxe",

        chest = "RewardChest",
        crystal = "CrystalCluster",
        meteor = "MeteorRock",
        tree = "CosmicTree",
    }
    if kind == "pet" then
        return buildPet(pets.byId(tostring(id)) or pets.list()[1], nil)
    end
    local meshName = meshMap[kind] or ""
    local meshes = ReplicatedStorage:FindFirstChild("GameMeshes")
    local tpl = if meshName ~= "" and meshes then meshes:FindFirstChild(meshName) else nil
    if tpl then
        local m = Instance.new("Model")
        tpl:Clone().Parent = m
        if color and (kind == "egg" or kind == "tool") then
            local largest: BasePart? = nil
            local volume = 0
            for _, item in m:GetDescendants() do
                if item:IsA("BasePart") then
                    local size = item.Size
                    local candidate = size.X * size.Y * size.Z
                    if candidate > volume then
                        largest, volume = item, candidate
                    end
                end
            end
            if largest then
                largest.Color = col
            end
        end
        return m
    end
    local m = Instance.new("Model")
    if kind == "egg" then
        makePart(m, Vector3.new(2.2, 2.9, 2.2), col, Enum.PartType.Ball)
    elseif kind == "tool" then
        makePart(m, Vector3.new(0.35, 3.0, 0.35), Color3.fromRGB(92, 62, 118))
        makePart(m, Vector3.new(2.2, 0.5, 0.5), col, nil, CFrame.new(0, 1.35, 0))
    else
        makePart(m, Vector3.new(2.2, 2.2, 2.2), col, Enum.PartType.Ball)
        for _, sx in { -0.45, 0.45 } do
            local cf = CFrame.new(sx, 0.35, -0.95)
            makePart(m, Vector3.new(0.6, 0.6, 0.4), Color3.new(1, 1, 1), Enum.PartType.Ball, cf)
        end
    end
    return m
end
