--!strict
local Icons = require(script.Parent.UiIcons)
local Theme = require(script.Parent.UiTheme)
local Actions = require(script.Parent.PanelActions)

return function(button: TextButton, icon: string, title: string, onOpen: () -> ())
    button.Text, button.AutoButtonColor = "", false
    Icons.tileIcon(button, icon, UDim2.fromOffset(29, 29), UDim2.fromOffset(3, 3), 6)
    local label = Instance.new("TextLabel")
    label.Text, label.Font, label.TextSize = title, Enum.Font.GothamBlack, 11
    label.TextColor3, label.BackgroundTransparency, label.ZIndex = Theme.TEXT, 1, 8
    label.Position, label.Size, label.Parent = UDim2.fromOffset(32, 0), UDim2.new(1, -35, 1, 0), button
    button.Activated:Connect(onOpen)
    Actions.register(button, onOpen)
    return label
end
