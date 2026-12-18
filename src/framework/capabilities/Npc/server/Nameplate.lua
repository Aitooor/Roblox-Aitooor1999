--!strict
-- Nameplate (server): builds floating BillboardGui nameplates above NPC heads.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dialog = require(ReplicatedStorage.Framework.Capability.Npc.Dialog)

local Nameplate = {}

local function makeLabel(
    name: string,
    size: UDim2,
    position: UDim2,
    color: Color3,
    text: string,
    parent: Instance
): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = color
    label.TextScaled = true
    label.Text = text
    label.Parent = parent
    return label
end

function Nameplate.attach(head: BasePart, npc: Dialog.NpcSpec)
    local gui = Instance.new("BillboardGui")
    gui.Name = "Nameplate"
    gui.Size = UDim2.fromOffset(180, 52)
    gui.StudsOffset = Vector3.new(0, 2.2, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 60
    gui.Parent = head

    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.fromScale(1, 1)
    container.BackgroundColor3 = Color3.fromRGB(14, 18, 30)
    container.BackgroundTransparency = 0.15
    container.BorderSizePixel = 0
    container.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = container

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(120, 220, 255)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.25
    stroke.Parent = container

    makeLabel(
        "NpcName",
        UDim2.fromScale(1, 0.58),
        UDim2.fromScale(0, 0.04),
        Color3.fromRGB(240, 246, 255),
        npc.Name,
        container
    )
    makeLabel(
        "NpcRole",
        UDim2.fromScale(1, 0.36),
        UDim2.fromScale(0, 0.6),
        Color3.fromRGB(120, 220, 255),
        npc.Role,
        container
    )
end

return Nameplate
