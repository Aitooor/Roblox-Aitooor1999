--!strict
-- Rows: draws the rows a tab was handed and routes a press back to the tab's handler.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Menu = require(ReplicatedStorage.Framework.Capability.Ui.Menu)
local Look = require(script.Parent.Look)
local Types = require(script.Parent.Types)
local buildRow = require(script.Parent.RowBuilder)

local function syncRows(current: Types.State, tab: Menu.Tab)
    local theme = current.theme
    local views = current.views[tab.Id]
    if not views then
        views = {}
        current.views[tab.Id] = views
    end

    local live: { [string]: boolean } = {}
    for order, row in ipairs(tab.Rows) do
        live[row.Id] = true
        local view = views[row.Id]
        if not view then
            view = buildRow(theme, current.list)
            views[row.Id] = view

            local id = row.Id
            view.button.Activated:Connect(function()
                local handler = current.handlers[tab.Id]
                if handler and view.button.Active then
                    handler(id)
                end
            end)
        end

        view.frame.LayoutOrder = order
        view.frame.Visible = current.selected == tab.Id
        view.label.Text = row.Label
        view.value.Text = row.Value
        view.button.Text = Menu.BUTTONS[row.Action]
        view.button.Visible = row.Action ~= "none"
        view.button.Active = row.Enabled
        view.button.Selectable = row.Enabled
        view.button.TextColor3 = Look.colour(if row.Enabled then theme.Text else theme.Disabled)
        view.button.BackgroundColor3 = Look.colour(if row.Enabled then theme.Accent else theme.Surface)
    end

    for id, view in pairs(views) do
        if not live[id] then
            view.frame:Destroy()
            views[id] = nil
        end
    end
end

return syncRows
