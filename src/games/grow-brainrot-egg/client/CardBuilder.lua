--!strict
-- Glossy arcade card builder with vertical gradient, shine strip, title stroke, and price pill.

local UiTheme = require(script.Parent.UiTheme)

local CardBuilder = {}

local function splitLabel(text: string): (string, string?)
    local idx = string.find(text, "\n", 1, true)
    if not idx then
        return text, nil
    end
    return string.sub(text, 1, idx - 1), string.sub(text, idx + 1)
end

function CardBuilder.make(parent: Instance, text: string, color: Color3, size: UDim2, onClick: (() -> ())?): TextButton
    local title, sub = splitLabel(text)
    local btn = Instance.new("TextButton")
    btn.Text, btn.Size, btn.AutoButtonColor = "", size, false
    btn.BackgroundColor3, btn.ClipsDescendants, btn.Parent = color, true, parent
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, color:Lerp(Color3.new(1, 1, 1), 0.42), 2)
    UiTheme.gloss(btn, color)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency, titleLbl.Font, titleLbl.TextScaled = 1, Enum.Font.GothamBlack, true
    titleLbl.TextColor3, titleLbl.TextStrokeTransparency = UiTheme.TEXT, 0.35
    titleLbl.TextStrokeColor3, titleLbl.ZIndex = Color3.fromRGB(16, 10, 34), 3
    titleLbl.Text = title
    titleLbl.Size = if sub then UDim2.new(1, -12, 0.52, -2) else UDim2.new(1, -12, 1, -8)
    titleLbl.Position = if sub then UDim2.fromOffset(6, 4) else UDim2.fromOffset(6, 4)
    titleLbl.Parent = btn

    if sub then
        local pill = Instance.new("Frame")
        pill.Size, pill.AnchorPoint = UDim2.new(1, -14, 0, 20), Vector2.new(0.5, 1)
        pill.Position, pill.BackgroundColor3 = UDim2.new(0.5, 0, 1, -5), Color3.fromRGB(14, 10, 34)
        pill.BackgroundTransparency, pill.ZIndex, pill.Parent = 0.22, 3, btn
        UiTheme.corner(pill, 7)

        local subLbl = Instance.new("TextLabel")
        subLbl.Size, subLbl.Position = UDim2.new(1, -8, 1, -2), UDim2.fromOffset(4, 1)
        subLbl.BackgroundTransparency, subLbl.Font, subLbl.TextScaled = 1, Enum.Font.GothamBold, true
        subLbl.TextColor3, subLbl.TextStrokeTransparency = UiTheme.GOLD, 0.45
        subLbl.Text, subLbl.ZIndex, subLbl.Parent = sub, 4, pill
    end

    if onClick then
        local scale = Instance.new("UIScale")
        scale.Parent = btn
        btn.MouseEnter:Connect(function()
            scale.Scale = 1.03
        end)
        btn.MouseLeave:Connect(function()
            scale.Scale = 1
        end)
        btn.Activated:Connect(onClick)
    end
    return btn
end

return CardBuilder
