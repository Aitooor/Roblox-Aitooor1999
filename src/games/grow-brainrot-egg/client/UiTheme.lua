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
            scale.Scale = math.clamp(math.min(cam.ViewportSize.X / 1000, cam.ViewportSize.Y / 460), 0.65, 1.15)
        end
    end
    update()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
    end
end

function UiTheme.gloss(parent: GuiObject, baseColor: Color3)
    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new(baseColor:Lerp(Color3.new(1, 1, 1), 0.25), baseColor:Lerp(Color3.new(), 0.2))
    grad.Rotation, grad.Parent = 90, parent
    local sheen = Instance.new("Frame")
    sheen.Name, sheen.Size, sheen.Position = "GlossSheen", UDim2.new(1, -6, 0.36, 0), UDim2.fromOffset(3, 2)
    sheen.BackgroundColor3, sheen.BackgroundTransparency = Color3.new(1, 1, 1), 0.78
    sheen.BorderSizePixel, sheen.ZIndex, sheen.Parent = 0, math.max(parent.ZIndex, 1) + 1, parent
    UiTheme.corner(sheen, 8)
end

function UiTheme.pillButton(parent: Instance, text: string, color: Color3, pos: UDim2, size: UDim2): TextButton
    local btn = Instance.new("TextButton")
    btn.Text, btn.Position, btn.Size = text, pos, size
    btn.BackgroundColor3, btn.TextColor3 = color, UiTheme.TEXT
    btn.Font, btn.TextScaled, btn.ClipsDescendants = Enum.Font.GothamBlack, true, true
    btn.TextStrokeTransparency, btn.TextStrokeColor3 = 0.35, Color3.fromRGB(18, 12, 36)
    btn.Parent = parent
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 4), UDim.new(0, 4)
    pad.PaddingTop, pad.PaddingBottom, pad.Parent = UDim.new(0, 2), UDim.new(0, 2), btn
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, color:Lerp(Color3.new(1, 1, 1), 0.38), 2)
    UiTheme.gloss(btn, color)
    return btn
end

function UiTheme.modalShell(parent: ScreenGui, title: string, onClose: () -> ()): Frame
    local frame = Instance.new("Frame")
    frame.Size, frame.AnchorPoint = UDim2.fromOffset(620, 390), Vector2.new(0.5, 0.5)
    frame.Position, frame.BackgroundColor3 = UDim2.fromScale(0.5, 0.5), UiTheme.BG_DARK
    frame.Visible, frame.ClipsDescendants, frame.Parent = false, true, parent
    UiTheme.corner(frame, 16)
    UiTheme.stroke(frame, UiTheme.BORDER, 3)
    UiTheme.gradient(frame)
    local bar = Instance.new("Frame")
    bar.Name, bar.Size = "HeaderBar", UDim2.new(1, 0, 0, 46)
    bar.BackgroundColor3, bar.BorderSizePixel, bar.Parent = UiTheme.BG_TOP, 0, frame
    UiTheme.gloss(bar, UiTheme.BG_TOP)
    local lbl = Instance.new("TextLabel")
    lbl.Text, lbl.Size, lbl.Position = title, UDim2.new(1, -76, 0, 44), UDim2.fromOffset(20, 2)
    lbl.BackgroundTransparency, lbl.TextColor3 = 1, UiTheme.TEXT
    lbl.Font, lbl.TextSize, lbl.ZIndex = Enum.Font.GothamBlack, 24, 3
    lbl.TextStrokeTransparency, lbl.TextXAlignment = 0.3, Enum.TextXAlignment.Left
    lbl.Parent = frame
    local close = Instance.new("TextButton")
    close.Name, close.Text = "CloseModal", "×"
    close.Position, close.Size = UDim2.new(1, -48, 0, 6), UDim2.fromOffset(38, 34)
    close.BackgroundColor3, close.TextColor3 = Color3.fromRGB(154, 38, 64), Color3.new(1, 1, 1)
    close.Font, close.TextSize, close.BorderSizePixel = Enum.Font.GothamBold, 26, 0
    close.Parent = frame
    UiTheme.corner(close, 9)
    UiTheme.stroke(close, UiTheme.CLOSE_RED, 2)
    close.ZIndex = 4
    close.Activated:Connect(onClose)
    return frame
end

return UiTheme
