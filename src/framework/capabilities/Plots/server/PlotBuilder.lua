--!strict
-- Spawns base plot pads in Workspace/PlayerPlots and places 3D prop parts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Grid = require(ReplicatedStorage.Framework.Capability.Plots.Grid)

local PlotBuilder = {}
local FOLDER_NAME = "PlayerPlots"

local function ensureFolder(): Folder
    local existing = workspace:FindFirstChild(FOLDER_NAME)
    if existing and existing:IsA("Folder") then
        return existing
    end
    local folder = Instance.new("Folder")
    folder.Name = FOLDER_NAME
    folder.Parent = workspace
    return folder
end

function PlotBuilder.claim(player: Player, plotIndex: number): BasePart
    local folder = ensureFolder()
    local pad = Instance.new("Part")
    pad.Name = `{player.Name}_Plot`
    pad.Size = Vector3.new(28, 1, 28)
    pad.Anchored = true
    pad.Material = Enum.Material.SmoothPlastic
    pad.Color = Color3.fromRGB(110, 165, 115)
    pad.Position = Vector3.new((plotIndex - 1) * 36, 0.5, 0)
    pad.Parent = folder
    return pad
end

function PlotBuilder.placeProp(pad: BasePart, prop: Grid.Prop, slotIndex: number): Part
    local offset = Grid.slotOffset(slotIndex)
    local part = Instance.new("Part")
    part.Name = prop.Id
    part.Size = Vector3.new(prop.Size[1], prop.Size[2], prop.Size[3])
    part.Color = Color3.fromRGB(prop.Color[1], prop.Color[2], prop.Color[3])
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored = true
    part.Position = pad.Position + Vector3.new(offset[1], offset[2] + prop.Size[2] * 0.5, offset[3])
    part.Parent = pad
    return part
end

function PlotBuilder.release(pad: BasePart?)
    if pad then
        pad:Destroy()
    end
end

function PlotBuilder.destroyAll()
    local folder = workspace:FindFirstChild(FOLDER_NAME)
    if folder then
        folder:Destroy()
    end
end

return PlotBuilder
