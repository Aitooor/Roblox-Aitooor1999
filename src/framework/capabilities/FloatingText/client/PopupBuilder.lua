--!strict
-- PopupBuilder (client): constructs lightweight anchored BillboardGui + TextLabel + UIStroke + UIScale.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.FloatingText.Spec)

local function buildPopup(pos: Vector3, text: string, style: Spec.Style): (Part, TextLabel, UIStroke, UIScale)
    local part = Instance.new("Part")
    part.Name = "FloatingTextPopup"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Transparency = 1
    part.Size = Vector3.new(0.2, 0.2, 0.2)
    part.Position = pos
    part.Parent = Workspace

    local gui = Instance.new("BillboardGui")
    gui.Adornee = part
    gui.AlwaysOnTop = true
    gui.LightInfluence = 0
    gui.Size = UDim2.fromOffset(180, 52)
    gui.StudsOffset = Vector3.new(0, 1.1, 0)
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextScaled = true
    label.TextColor3 = Color3.fromRGB(style.Color[1], style.Color[2], style.Color[3])
    label.Parent = gui

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Color3.fromRGB(16, 16, 22)
    stroke.Parent = label

    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 0.2
    uiScale.Parent = label

    return part, label, stroke, uiScale
end

return buildPopup
