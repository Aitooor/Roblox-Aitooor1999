--!strict
-- CardGrid: responsive grid layout + automatic gamepad focus target.

local GuiService = game:GetService("GuiService")

local CardItemView = require(script.Parent.CardItemView)

local CardGrid = {}

export type CardItem = CardItemView.CardItem

function CardGrid.ensureLayout(container: Instance, cellW: number?, cellH: number?)
    local existing = container:FindFirstChildOfClass("UIGridLayout")
    if existing then
        return existing
    end
    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.fromOffset(cellW or 168, cellH or 178)
    grid.CellPadding = UDim2.fromOffset(12, 12)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = container
    return grid
end

function CardGrid.render(container: ScrollingFrame, items: { CardItem }, focusFirst: boolean?)
    for _, child in container:GetChildren() do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
    CardGrid.ensureLayout(container)

    local firstBtn: TextButton? = nil
    for idx, item in items do
        local _, btn = CardItemView.build(container, idx, item)
        if not item.disabled and not firstBtn then
            firstBtn = btn
        end
    end

    if focusFirst and firstBtn then
        GuiService.SelectedObject = firstBtn
    end
end

return CardGrid
