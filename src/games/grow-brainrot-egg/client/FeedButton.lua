--!strict
local Theme = require(script.Parent.UiTheme)

return function(card: Frame)
    return function(text: string, x: number, y: number, w: number, action: () -> ())
        local b = Instance.new("TextButton")
        b.Size, b.Position, b.Text, b.TextColor3 = UDim2.fromOffset(w, 38), UDim2.fromOffset(x, y), text, Theme.TEXT
        b.BackgroundColor3, b.Font, b.TextSize, b.ZIndex, b.Parent = Theme.BG_DARK, Enum.Font.GothamBold, 15, 112, card
        Theme.corner(b, 8)
        Theme.stroke(b, Theme.BORDER, 1)
        Theme.feedback(b)
        b.Activated:Connect(action)
    end
end
