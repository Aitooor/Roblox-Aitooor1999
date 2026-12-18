--!strict
-- Part construction helpers for the server-side Obby course.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Course = require(ReplicatedStorage.Framework.Capability.Obby.Course)

local Parts = {}

function Parts.makePart(name: string, position: { number }, size: { number }, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Position = Vector3.new(position[1], position[2], position[3])
    part.Size = Vector3.new(size[1], size[2], size[3])
    part.Anchored = true
    part.Parent = parent
    return part
end

function Parts.buildCheckpointTag(cp: Course.Checkpoint, parent: Part)
    local gui = Instance.new("BillboardGui")
    gui.Name = "CheckpointTag"
    gui.Size = UDim2.fromOffset(150, 50)
    gui.StudsOffset = Vector3.new(0, 4, 0)
    gui.AlwaysOnTop = true
    gui.Parent = parent

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = if cp.IsFinish then Color3.fromRGB(255, 220, 80) else Color3.fromRGB(120, 235, 255)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = if cp.IsFinish
        then `FINISH\n+{cp.Reward} Coins`
        elseif cp.Reward > 0 then `Checkpoint {cp.Index}\n+{cp.Reward} Coins`
        else `Start (CP {cp.Index})`
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label
end

function Parts.buildPlatforms(platforms: { Course.Platform }, folder: Folder)
    for _, platform in ipairs(platforms) do
        local part = Parts.makePart(`Platform_{platform.Id}`, platform.Position, platform.Size, folder)
        part.Color = Color3.fromRGB(platform.Color[1], platform.Color[2], platform.Color[3])
        part.Material = Enum.Material.SmoothPlastic
    end
end

return Parts
