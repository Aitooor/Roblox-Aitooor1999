--!strict
-- One draft card: shell, rarity badge, title, divider, description and pick hint.

local Theme = require(game:GetService("ReplicatedStorage").Framework.Capability.Ui.Theme)
local Badge = require(script.Parent.Badge)
local Style = require(script.Parent.Style)

local Card = {}

function Card.build(row: Frame, card: any, index: number, theme: Theme.Spec, font: Enum.Font, pick: (any) -> ())
    local rarityKey = tostring(card.Rarity)
    local rarityColor = Style.rarityColor(card.Rarity, theme)

    local btn = Instance.new("TextButton")
    btn.Name = card.Id
    btn.Size = UDim2.fromOffset(186, 198)
    btn.BackgroundColor3 = Style.colour(theme.Surface)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = true
    btn.Parent = row

    local corner = Instance.new("UICorner")
    corner.CornerRadius = Style.cornerRadius(theme, 0)
    corner.Parent = btn

    local cardGrad = Instance.new("UIGradient")
    cardGrad.Rotation = 90
    cardGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 224)),
    })
    cardGrad.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = rarityColor
    stroke.Thickness = math.max(1, theme.StrokeThickness)
    stroke.Parent = btn

    Badge.build(btn, rarityKey, rarityColor, theme, font)

    local title = Instance.new("TextLabel")
    title.Position = UDim2.fromOffset(10, 44)
    title.Size = UDim2.new(1, -20, 0, 40)
    title.BackgroundTransparency = 1
    title.Font = font
    title.TextSize = 17
    title.TextColor3 = Style.colour(theme.Text)
    title.TextWrapped = true
    title.Text = tostring(card.Title)
    title.Parent = btn

    local divider = Instance.new("Frame")
    divider.Name = "Divider"
    divider.Position = UDim2.fromOffset(20, 90)
    divider.Size = UDim2.new(1, -40, 0, 1)
    divider.BackgroundColor3 = rarityColor
    divider.BackgroundTransparency = 0.65
    divider.BorderSizePixel = 0
    divider.Parent = btn

    local desc = Instance.new("TextLabel")
    desc.Position = UDim2.fromOffset(12, 98)
    desc.Size = UDim2.new(1, -24, 0, 72)
    desc.BackgroundTransparency = 1
    desc.Font = font
    desc.TextSize = 14
    desc.TextColor3 = Style.colour(theme.Muted)
    desc.TextWrapped = true
    desc.Text = tostring(card.Description)
    desc.Parent = btn

    local pickHint = Instance.new("TextLabel")
    pickHint.Position = UDim2.new(0, 10, 1, -22)
    pickHint.Size = UDim2.new(1, -20, 0, 16)
    pickHint.BackgroundTransparency = 1
    pickHint.Font = font
    pickHint.TextSize = 11
    pickHint.TextColor3 = rarityColor
    pickHint.Text = if index <= 3 then `[{index}] SELECT` else "SELECT"
    pickHint.Parent = btn

    btn.Activated:Connect(function()
        pick(card)
    end)
end

return Card
