--!strict
-- Glossy arcade card builder with optional live 3D ViewportFrame, spring hover, and price pill.

local TweenService = game:GetService("TweenService")
local UiTheme = require(script.Parent.UiTheme)
local ViewportPreview = require(script.Parent.ViewportPreview)

local CardBuilder = {}

local function splitLabel(text: string): (string, string?)
    local idx = string.find(text, "\n", 1, true)
    if not idx then
        return text, nil
    end
    return string.sub(text, 1, idx - 1), string.sub(text, idx + 1)
end

function CardBuilder.make(
    parent: Instance,
    text: string,
    color: Color3,
    size: UDim2,
    onClick: (() -> ())?,
    preview: ViewportPreview.PreviewSpec?
): TextButton
    local title, sub = splitLabel(text)
    local btn = Instance.new("TextButton")
    btn.Text, btn.Size, btn.AutoButtonColor = "", size, false
    btn.BackgroundColor3, btn.ClipsDescendants, btn.Parent = color, true, parent
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, color:Lerp(Color3.new(1, 1, 1), 0.45), 2)
    UiTheme.gloss(btn, color)

    local leftPad = 6
    if preview then
        ViewportPreview.attach(btn, preview, UDim2.new(0, 48, 1, -6), UDim2.fromOffset(3, 3))
        leftPad = 52
    end

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency, titleLbl.Font, titleLbl.TextScaled = 1, Enum.Font.GothamBlack, true
    titleLbl.TextColor3, titleLbl.TextStrokeTransparency = UiTheme.TEXT, 0.3
    titleLbl.TextStrokeColor3, titleLbl.ZIndex = Color3.fromRGB(16, 10, 34), 3
    titleLbl.Text = title
    titleLbl.Size = if sub then UDim2.new(1, -(leftPad + 6), 0.52, -2) else UDim2.new(1, -(leftPad + 6), 1, -8)
    titleLbl.Position = UDim2.fromOffset(leftPad, 4)
    titleLbl.Parent = btn

    if sub then
        local pill = Instance.new("Frame")
        pill.Size, pill.AnchorPoint = UDim2.new(1, -(leftPad + 8), 0, 20), Vector2.new(1, 1)
        pill.Position, pill.BackgroundColor3 = UDim2.new(1, -5, 1, -5), Color3.fromRGB(14, 10, 34)
        pill.BackgroundTransparency, pill.ZIndex, pill.Parent = 0.2, 3, btn
        UiTheme.corner(pill, 7)

        local subLbl = Instance.new("TextLabel")
        subLbl.Size, subLbl.Position = UDim2.new(1, -8, 1, -2), UDim2.fromOffset(4, 1)
        subLbl.BackgroundTransparency, subLbl.Font, subLbl.TextScaled = 1, Enum.Font.GothamBold, true
        subLbl.TextColor3, subLbl.TextStrokeTransparency = UiTheme.GOLD, 0.4
        subLbl.Text, subLbl.ZIndex, subLbl.Parent = sub, 4, pill
    end

    if onClick then
        local scale = Instance.new("UIScale")
        scale.Parent = btn
        local spring = TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        btn.MouseEnter:Connect(function()
            TweenService:Create(scale, spring, { Scale = 1.04 }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(scale, spring, { Scale = 1 }):Play()
        end)
        btn.MouseButton1Down:Connect(function()
            TweenService:Create(scale, spring, { Scale = 0.95 }):Play()
        end)
        btn.MouseButton1Up:Connect(function()
            TweenService:Create(scale, spring, { Scale = 1.04 }):Play()
        end)
        btn.Activated:Connect(onClick)
    end
    return btn
end

return CardBuilder
