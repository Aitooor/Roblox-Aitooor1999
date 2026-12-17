--!strict
-- Plain centred text label used by the stats panel.

return function(parent: Instance, order: number, size: number, color: Color3, font: Enum.Font): TextLabel
    local label = Instance.new("TextLabel")
    label.LayoutOrder = order
    label.BackgroundTransparency = 1
    label.AutomaticSize = Enum.AutomaticSize.X
    label.Size = UDim2.fromOffset(0, size + 8)
    label.Font = font
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextSize = size
    label.TextColor3 = color
    label.Text = ""
    label.Parent = parent
    return label
end
