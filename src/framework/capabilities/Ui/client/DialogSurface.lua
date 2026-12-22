--!strict
local Visual = require(script.Parent.Visual)
type Colors = { dark: Color3, surface: Color3, border: Color3, text: Color3 }

return function(gui: ScreenGui, message: string, colors: Colors)
    local shield = Instance.new("TextButton")
    shield.Name, shield.Text, shield.Selectable = "ActionShield", "", false
    shield.Size, shield.BackgroundColor3, shield.BackgroundTransparency = UDim2.fromScale(1, 1), colors.dark, 0.28
    shield.ZIndex, shield.Parent = 120, gui
    local card = Instance.new("Frame")
    card.Size, card.AnchorPoint, card.Position =
        UDim2.fromOffset(470, 308), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    card.BackgroundColor3, card.ZIndex, card.Parent = colors.surface, 121, shield
    card.SelectionGroup = true
    Visual.corner(card, 20)
    Visual.stroke(card, colors.border, 3)
    local label = Instance.new("TextLabel")
    label.Size, label.Position = UDim2.new(1, -32, 0, 203), UDim2.fromOffset(16, 12)
    label.Text, label.TextColor3, label.TextScaled = message, colors.text, true
    label.Font, label.BackgroundTransparency, label.ZIndex, label.Parent = Enum.Font.GothamBold, 1, 122, card
    local limit = Instance.new("UITextSizeConstraint")
    limit.MaxTextSize, limit.Parent = 22, label
    return shield, card
end
