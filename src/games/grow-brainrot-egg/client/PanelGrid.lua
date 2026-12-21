--!strict
return function(shell: Frame)
    local grid = Instance.new("ScrollingFrame")
    grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
    grid.CanvasSize = UDim2.new()
    grid.ScrollBarThickness = 5
    grid.ScrollBarImageColor3 = Color3.fromRGB(188, 136, 255)
    grid.Position = UDim2.fromOffset(18, 88)
    grid.Size = UDim2.new(1, -36, 1, -104)
    grid.BackgroundTransparency = 1
    grid.BorderSizePixel = 0
    grid.ZIndex = 4
    grid.Parent = shell
    local layout = Instance.new("UIGridLayout")
    layout.CellSize = UDim2.fromOffset(188, 62)
    layout.CellPadding = UDim2.fromOffset(8, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = grid
    return grid, layout
end
