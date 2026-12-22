--!strict
return function(shell: Frame): Frame
    local grid = Instance.new("Frame")
    grid.Name, grid.BackgroundTransparency, grid.ClipsDescendants = "PageGrid", 1, false
    grid.Position, grid.Size = UDim2.fromOffset(18, 134), UDim2.new(1, -36, 1, -184)
    grid.ZIndex, grid.Parent = 4, shell
    local layout = Instance.new("UIGridLayout")
    layout.CellSize, layout.CellPadding = UDim2.fromOffset(328, 107), UDim2.fromOffset(8, 8)
    layout.SortOrder, layout.Parent = Enum.SortOrder.LayoutOrder, grid
    return grid
end
