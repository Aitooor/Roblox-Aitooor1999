--!strict
local layout = require(game.ReplicatedStorage.Framework.Capability.Ui.Layout)
return function(grid: UIGridLayout, dense: boolean)
    local gap = 8
    local columns = layout.columns(584, if dense then 138 else 180, gap)
    local width = math.floor((584 - (columns - 1) * gap) / columns)
    grid.CellSize = UDim2.fromOffset(width, if dense then 68 else 72)
    grid.CellPadding = UDim2.fromOffset(gap, gap)
end
