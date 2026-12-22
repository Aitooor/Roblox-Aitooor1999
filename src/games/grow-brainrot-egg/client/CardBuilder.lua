--!strict
-- Glossy arcade card builder with opaque vibrant color, border, live 3D ViewportFrame, and price pill.

local UiTheme = require(script.Parent.UiTheme)
local addArt = require(script.Parent.CardArt)
local Actions = require(script.Parent.PanelActions)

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
    preview: any,
    tab: string
): TextButton
    local title, sub = splitLabel(text)
    local btn = Instance.new("TextButton")
    btn.Text, btn.Size, btn.AutoButtonColor = "", size, false
    local surface = Color3.fromRGB(25, 18, 53):Lerp(color, if onClick then 0.56 else 0.32)
    btn.BackgroundColor3, btn.BackgroundTransparency = surface, 0
    btn.BorderSizePixel, btn.ZIndex, btn.Parent = 0, 5, parent
    UiTheme.corner(btn, 12)
    UiTheme.stroke(btn, color:Lerp(Color3.new(1, 1, 1), 0.55), 2.4)
    UiTheme.gloss(btn, surface)

    local leftPad = 111
    addArt(btn, tab, preview, color)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency, titleLbl.Font, titleLbl.TextScaled = 1, Enum.Font.GothamBlack, true
    titleLbl.TextColor3, titleLbl.TextStrokeTransparency = UiTheme.TEXT, 0.5
    titleLbl.TextStrokeColor3, titleLbl.ZIndex = Color3.fromRGB(16, 10, 34), 7
    titleLbl.Text = title
    titleLbl.TextWrapped = true
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Size = if sub then UDim2.new(1, -(leftPad + 12), 0, 51) else UDim2.new(1, -(leftPad + 12), 1, -14)
    titleLbl.Position = UDim2.fromOffset(leftPad, 7)
    titleLbl.Parent = btn
    local tLimit = Instance.new("UITextSizeConstraint")
    tLimit.MaxTextSize, tLimit.MinTextSize, tLimit.Parent = 22, 12, titleLbl

    if sub then
        local pill = Instance.new("Frame")
        pill.Size, pill.AnchorPoint = UDim2.new(1, -(leftPad + 12), 0, 36), Vector2.new(1, 1)
        pill.Position, pill.BackgroundColor3 =
            UDim2.new(1, -12, 1, -11),
            if onClick then color:Lerp(Color3.fromRGB(16, 12, 38), 0.35) else Color3.fromRGB(16, 12, 38)
        pill.BackgroundTransparency, pill.ZIndex, pill.Parent = 0, 7, btn
        UiTheme.corner(pill, 8)
        UiTheme.stroke(pill, color:Lerp(Color3.new(1, 1, 1), 0.35), 1.2)

        local subLbl = Instance.new("TextLabel")
        subLbl.Size, subLbl.Position = UDim2.new(1, -8, 1, -2), UDim2.fromOffset(4, 1)
        subLbl.BackgroundTransparency, subLbl.Font, subLbl.TextScaled = 1, Enum.Font.GothamBlack, true
        subLbl.TextColor3, subLbl.TextStrokeTransparency = UiTheme.TEXT, 0.3
        subLbl.Text, subLbl.ZIndex, subLbl.Parent = sub, 8, pill
        local sLimit = Instance.new("UITextSizeConstraint")
        sLimit.MaxTextSize, sLimit.MinTextSize, sLimit.Parent = 19, 12, subLbl
    elseif onClick then
        titleLbl.Text ..= "  ›"
    end

    if onClick then
        UiTheme.feedback(btn)
        btn.Activated:Connect(onClick)
        Actions.register(btn, onClick)
    end
    return btn
end

return CardBuilder
