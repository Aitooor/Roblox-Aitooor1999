--!strict
local kit = game.ReplicatedStorage.Framework.Capability.Ui
local Pages = require(kit.PageModel)
local controls = require(script.Parent.Parent.Parent.Framework.Capability.Ui.PageControls)
local Card = require(script.Parent.CardBuilder)
local Focus = require(script.Parent.PanelFocus)
local Actions = require(script.Parent.PanelActions)

type Entry = (Frame) -> GuiObject
local CAPACITY = 4

return function(shell: Frame, onChange: () -> ())
    local grid = require(script.Parent.PanelGrid)(shell)
    local entries: { Entry } = {}
    local positions: { [string]: number } = {}
    local tab = ""
    local update = controls(shell, function(page: number)
        positions[tab] = page
        onChange()
    end, Actions.register)

    local function widget(build: Entry)
        table.insert(entries, build)
    end
    local function add(label: string, color: Color3, click: (() -> ())?, preview: any?)
        widget(function(parent: Frame): GuiObject
            local button = Card.make(parent, label, color, UDim2.fromOffset(328, 107), click, preview, tab)
            button.Selectable = click ~= nil
            return button
        end)
    end
    local function begin(name: string)
        tab = name
        table.clear(entries)
    end
    local function draw()
        local order = Focus.before(grid)
        for _, child in grid:GetChildren() do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end
        local page = update(positions[tab] or 1, #entries, CAPACITY)
        positions[tab] = page
        local first, last = Pages.range(page, #entries, CAPACITY)
        for index = first, last do
            local item = entries[index](grid)
            item.LayoutOrder = index
        end
        Focus.restore(grid, order)
    end
    return { begin = begin, add = add, widget = widget, draw = draw, grid = grid }
end
