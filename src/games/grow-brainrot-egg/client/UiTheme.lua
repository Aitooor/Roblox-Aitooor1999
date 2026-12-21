--!strict
-- Shared Arcade Purple UI helpers matching ThemeDefaults.ARCADE_PURPLE.

local UiTheme = {}

UiTheme.BG_DARK = Color3.fromRGB(17, 19, 49)
UiTheme.BG_TOP = Color3.fromRGB(69, 39, 122)
UiTheme.BORDER = Color3.fromRGB(188, 136, 255)
UiTheme.CLOSE_RED = Color3.fromRGB(224, 62, 86)
UiTheme.GOLD = Color3.fromRGB(255, 206, 56)
UiTheme.GREEN = Color3.fromRGB(66, 214, 148)
UiTheme.TEXT = Color3.fromRGB(255, 255, 255)

function UiTheme.corner(parent: Instance, radius: number?)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 14)
    c.Parent = parent
end

function UiTheme.stroke(parent: Instance, color: Color3?, thickness: number?)
    local s = Instance.new("UIStroke")
    s.Color = color or UiTheme.BORDER
    s.Thickness = thickness or 2
    s.Parent = parent
end

function UiTheme.gradient(parent: Instance)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(UiTheme.BG_TOP, UiTheme.BG_DARK)
    g.Rotation = 90
    g.Parent = parent
end

function UiTheme.responsiveScale(gui: ScreenGui)
    local scale = Instance.new("UIScale")
    scale.Parent = gui
    local function update()
        local cam = workspace.CurrentCamera
        if cam then
            scale.Scale = math.clamp(math.min(cam.ViewportSize.X / 1100, cam.ViewportSize.Y / 680), 0.65, 1.15)
        end
    end
    update()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
    end
end

function UiTheme.pillButton(parent: Instance, text: string, color: Color3, pos: UDim2, size: UDim2): TextButton
    local btn = Instance.new("TextButton")
    btn.Text = text
    btn.Position = pos
    btn.Size = size
    btn.BackgroundColor3 = color
    btn.TextColor3 = UiTheme.TEXT
    btn.Font = Enum.Font.GothamBlack
    btn.TextScaled = true
    btn.Parent = parent
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, UiTheme.BORDER, 2)
    return btn
end

function UiTheme.modalShell(parent: ScreenGui, title: string, onClose: () -> ()): Frame
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(620, 390)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.BackgroundColor3 = UiTheme.BG_DARK
    frame.Visible = false
    frame.Parent = parent
    UiTheme.corner(frame, 14)
    UiTheme.stroke(frame, UiTheme.BORDER, 2)
    UiTheme.gradient(frame)
    local lbl = Instance.new("TextLabel")
    lbl.Text = title
    lbl.Size = UDim2.new(1, -76, 0, 44)
    lbl.Position = UDim2.fromOffset(20, 8)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = UiTheme.TEXT
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextSize = 24
    lbl.Parent = frame
    local close = UiTheme.pillButton(frame, "X", UiTheme.CLOSE_RED, UDim2.new(1, -50, 0, 10), UDim2.fromOffset(36, 36))
    close.Activated:Connect(onClose)
    return frame
end

return UiTheme
