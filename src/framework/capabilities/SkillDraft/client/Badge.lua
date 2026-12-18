--!strict
-- The rarity badge at the top of a draft card.

local Theme = require(game:GetService("ReplicatedStorage").Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)

local Badge = {}

function Badge.build(parent: GuiObject, rarityKey: string, rarityColor: Color3, theme: Theme.Spec, font: Enum.Font)
    local badge = Instance.new("Frame")
    badge.Name = "RarityBadge"
    badge.AnchorPoint = Vector2.new(0.5, 0)
    badge.Position = UDim2.new(0.5, 0, 0, 12)
    badge.Size = UDim2.fromOffset(112, 24)
    badge.BackgroundColor3 = rarityColor
    badge.BackgroundTransparency = 0.82
    badge.BorderSizePixel = 0
    badge.Parent = parent

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = Style.cornerRadius(theme, -4)
    badgeCorner.Parent = badge

    local badgeStroke = Instance.new("UIStroke")
    badgeStroke.Color = rarityColor
    badgeStroke.Thickness = 1
    badgeStroke.Transparency = 0.35
    badgeStroke.Parent = badge

    local rarity = Instance.new("TextLabel")
    rarity.Size = UDim2.fromScale(1, 1)
    rarity.BackgroundTransparency = 1
    rarity.Font = font
    rarity.TextSize = 12
    rarity.TextColor3 = rarityColor
    rarity.Text = string.upper(rarityKey)
    rarity.Parent = badge
end

return Badge
