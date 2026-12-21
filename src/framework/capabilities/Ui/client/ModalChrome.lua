--!strict
-- ModalChrome: builds the styled panel, gradient, stroke, header, and red close button.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local KitTheme = require(ReplicatedStorage.Framework.Capability.Ui.KitTheme)

local ModalChrome = {}

function ModalChrome.build(overlay: Instance, title: string, onClose: () -> ())
    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.fromOffset(780, 480)
    panel.BackgroundColor3 = KitTheme.Colors.BgTop
    panel.BorderSizePixel = 0
    panel.ZIndex = 41
    panel.Parent = overlay

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 22)
    corner.Parent = panel
    local grad = Instance.new("UIGradient")
    grad.Rotation = 90
    grad.Color = ColorSequence.new(KitTheme.Colors.BgTop, KitTheme.Colors.BgBottom)
    grad.Parent = panel
    local stroke = Instance.new("UIStroke")
    stroke.Color = KitTheme.Colors.Border
    stroke.Thickness = 3.5
    stroke.Parent = panel

    local uiScale = Instance.new("UIScale")
    uiScale.Parent = panel
    local function refreshScale()
        local cam = Workspace.CurrentCamera
        if cam then
            uiScale.Scale = KitTheme.computeScale(cam.ViewportSize.X, cam.ViewportSize.Y)
        end
    end
    refreshScale()

    local header = Instance.new("TextLabel")
    header.Position = UDim2.fromOffset(24, 14)
    header.Size = UDim2.new(1, -96, 0, 38)
    header.BackgroundTransparency = 1
    header.Font = Enum.Font.GothamBlack
    header.TextSize = 26
    header.TextColor3 = KitTheme.Colors.TextPrimary
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Text = title
    header.ZIndex = 42
    header.Parent = panel

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseButton"
    closeBtn.AnchorPoint = Vector2.new(1, 0)
    closeBtn.Position = UDim2.new(1, -14, 0, 12)
    closeBtn.Size = UDim2.fromOffset(42, 42)
    closeBtn.BackgroundColor3 = KitTheme.Colors.CloseRed
    closeBtn.Font = Enum.Font.GothamBlack
    closeBtn.TextSize = 22
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Text = "×"
    closeBtn.ZIndex = 43
    closeBtn.Parent = panel
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(1, 0)
    cc.Parent = closeBtn
    closeBtn.Activated:Connect(onClose)

    return panel, header, refreshScale
end

return ModalChrome
