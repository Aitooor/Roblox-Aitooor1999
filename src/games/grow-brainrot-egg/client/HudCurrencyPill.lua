--!strict
local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)

return function(p: Instance, col: Color3, rim: Color3, order: number, icon: string?, txt: string): TextLabel
    local pill = Instance.new("Frame")
    pill.Size, pill.LayoutOrder, pill.BackgroundColor3, pill.ClipsDescendants, pill.Parent =
        UDim2.fromOffset(156, 44), order, col, true, p
    UiTheme.corner(pill, 14)
    UiTheme.stroke(pill, rim, 2.5)
    UiTheme.gloss(pill, col)
    if icon then
        UiIcons.badge(pill, icon, UDim2.fromOffset(24, 24), UDim2.fromOffset(8, 10))
    end
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -40, 1, 0), UDim2.fromOffset(35, 0), 1
    lbl.Font, lbl.TextSize, lbl.TextColor3 = Enum.Font.GothamBlack, 16, UiTheme.TEXT
    lbl.TextStrokeTransparency, lbl.TextScaled, lbl.ZIndex, lbl.Text, lbl.Parent = 0.25, true, 3, txt, pill
    return lbl
end
