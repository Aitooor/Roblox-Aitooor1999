--!strict
local theme = require(script.Parent.UiTheme)
local icons = require(script.Parent.UiIcons)

return function(parent: Instance, id: string, label: string, color: Color3, y: number): (TextButton, TextLabel)
    local button = Instance.new("TextButton")
    button.Name, button.Text, button.AutoButtonColor = id .. "Action", "", false
    button.Position, button.Size = UDim2.fromOffset(0, y), UDim2.fromOffset(118, 58)
    button.BackgroundColor3, button.Parent = color:Lerp(theme.BG_DARK, 0.45), parent
    theme.corner(button, 14)
    theme.stroke(button, color:Lerp(Color3.new(1, 1, 1), 0.35), 2)
    theme.feedback(button)
    icons.tileIcon(button, id, UDim2.fromOffset(42, 42), UDim2.fromOffset(3, 8))
    local text = Instance.new("TextLabel")
    text.Size, text.Position = UDim2.new(1, -48, 1, -8), UDim2.fromOffset(46, 4)
    text.BackgroundTransparency, text.Font, text.TextSize = 1, Enum.Font.GothamBlack, 14
    text.TextColor3, text.TextWrapped, text.Text, text.Parent = Color3.new(1, 1, 1), true, label, button
    return button, text
end
