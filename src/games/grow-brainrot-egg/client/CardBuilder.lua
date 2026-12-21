--!strict
-- Glossy arcade card builder with opaque vibrant color, border, live 3D ViewportFrame, and price pill.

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
    btn.BackgroundColor3, btn.BackgroundTransparency = color, 0
    btn.BorderSizePixel, btn.ClipsDescendants, btn.ZIndex, btn.Parent = 0, true, 5, parent
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, color:Lerp(Color3.new(1, 1, 1), 0.55), 2.4)
    UiTheme.gloss(btn, color)

    local leftPad = 8
    if preview then
        local vp = ViewportPreview.attach(btn, preview, UDim2.new(0, 50, 1, -8), UDim2.fromOffset(4, 4))
        vp.ZIndex = 6
        leftPad = 56
    end

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency, titleLbl.Font, titleLbl.TextScaled = 1, Enum.Font.GothamBlack, true
    titleLbl.TextColor3, titleLbl.TextStrokeTransparency = UiTheme.TEXT, 0.22
    titleLbl.TextStrokeColor3, titleLbl.ZIndex = Color3.fromRGB(16, 10, 34), 7
    titleLbl.Text = title
    titleLbl.Size = if sub then UDim2.new(1, -(leftPad + 10), 0.48, -2) else UDim2.new(1, -(leftPad + 10), 1, -10)
    titleLbl.Position = UDim2.fromOffset(leftPad, 5)
    titleLbl.Parent = btn
    local tLimit = Instance.new("UITextSizeConstraint")
    tLimit.MaxTextSize, tLimit.Parent = 14, titleLbl

    if sub then
        local pill = Instance.new("Frame")
        pill.Size, pill.AnchorPoint = UDim2.new(1, -(leftPad + 10), 0, 22), Vector2.new(1, 1)
        pill.Position, pill.BackgroundColor3 = UDim2.new(1, -6, 1, -5), Color3.fromRGB(16, 12, 38)
        pill.BackgroundTransparency, pill.ZIndex, pill.Parent = 0.08, 7, btn
        UiTheme.corner(pill, 8)
        UiTheme.stroke(pill, color:Lerp(Color3.new(1, 1, 1), 0.35), 1.2)

        local subLbl = Instance.new("TextLabel")
        subLbl.Size, subLbl.Position = UDim2.new(1, -8, 1, -2), UDim2.fromOffset(4, 1)
        subLbl.BackgroundTransparency, subLbl.Font, subLbl.TextScaled = 1, Enum.Font.GothamBlack, true
        subLbl.TextColor3, subLbl.TextStrokeTransparency = UiTheme.GOLD, 0.3
        subLbl.Text, subLbl.ZIndex, subLbl.Parent = sub, 8, pill
        local sLimit = Instance.new("UITextSizeConstraint")
        sLimit.MaxTextSize, sLimit.Parent = 12, subLbl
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
