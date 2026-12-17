--!strict
-- Tabs: the tab strip. Only the tab set changes it; a state push updates the rows it already has.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Menu = require(ReplicatedStorage.Framework.Capability.Ui.Menu)
local Look = require(script.Parent.Look)
local Types = require(script.Parent.Types)

local Tabs = {}

function Tabs.show(current: Types.State, id: string)
    current.selected = id
    for _, tab in ipairs(current.tabs) do
        local button = current.tabButtons[tab.Id]
        local active = tab.Id == id
        button.TextColor3 = Look.colour(if active then current.theme.Background else current.theme.Muted)
        button.BackgroundColor3 = Look.colour(if active then current.theme.Accent else current.theme.Surface)
        for _, view in pairs(current.views[tab.Id] or {}) do
            view.frame.Visible = active
        end
    end
end

local function tabButton(current: Types.State, tab: Menu.Tab, order: number): TextButton
    local theme = current.theme
    local button = Instance.new("TextButton")
    button.Name = tab.Id
    button.LayoutOrder = order
    button.Size = UDim2.fromOffset(72, theme.RowHeight - 10)
    button.AutomaticSize = Enum.AutomaticSize.X
    button.Text = tab.Label
    button.Selectable = true
    Look.text(button, theme.ButtonSize, theme.Muted, theme.Font)
    button.TextXAlignment = Enum.TextXAlignment.Center
    Look.style(button, theme, theme.Surface)

    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingLeft = UDim.new(0, 12)
    tabPadding.PaddingRight = UDim.new(0, 12)
    tabPadding.Parent = button
    button.Activated:Connect(function()
        Tabs.show(current, tab.Id)
    end)
    button.Parent = current.strip
    return button
end

function Tabs.sync(current: Types.State, spec: Menu.Spec)
    for order, tab in ipairs(spec.Tabs) do
        local existing = current.tabButtons[tab.Id]
        if existing then
            existing.Text = tab.Label
        else
            current.tabButtons[tab.Id] = tabButton(current, tab, order)
        end
        current.tabs[order] = tab
    end
end

return Tabs
