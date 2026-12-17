--!strict
-- Builds one toast label.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)

return function(parent: Instance, text: string, order: number, theme: Theme.Spec): TextLabel
    local label = Instance.new("TextLabel")
    label.BackgroundColor3 = Style.colour(theme.Surface)
    label.BackgroundTransparency = 0.15
    label.BorderSizePixel = 0
    label.TextColor3 = Style.colour(theme.Text)
    label.Font = Style.fontEnum(theme.Font)
    label.TextSize = 18
    label.LayoutOrder = order
    label.Size = UDim2.new(1, 0, 0, 34)
    label.Text = text
    label.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = Style.cornerRadius(theme, -2)
    corner.Parent = label

    if theme.StrokeThickness > 0 then
        local stroke = Instance.new("UIStroke")
        stroke.Color = Style.colour(theme.Accent)
        stroke.Thickness = math.max(1, theme.StrokeThickness * 0.5)
        stroke.Transparency = 0.35
        stroke.Parent = label
    end

    return label
end
