--!strict
-- Ui (client): the one screen the player opens. The shell is built **once** from the pure theme, and
-- each capability fills its own tab through `render`. The screen decides nothing: it draws the rows it
-- is handed, and a click goes back to whoever handed them over.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Menu = require(ReplicatedStorage.Framework.Capability.Ui.Menu)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Bind = require(script.Bind)
local Help = require(script.Help)
local Rows = require(script.Rows)
local Shell = require(script.Shell)
local Tabs = require(script.Tabs)
local Types = require(script.Types)
local setOpen = require(script.Visibility)

local Ui = { Id = "Ui" }

local state: Types.State? = nil

function Ui.Init(ctx: any): any
    if state then
        state.gui:Destroy()
    end

    local theme = Theme.normalise(ctx.Config)
    local current = Shell(theme)
    state = current
    if ctx.Config and ctx.Config.CustomHud then
        current.gui.Enabled = false
    else
        Bind(current)
    end

    local api = {
        -- A capability fills its own tab: the first call for an id creates the tab, later calls
        -- update its rows, and the handler receives the id of the row that was pressed.
        render = function(id: string, label: string, rows: { any }, onRow: (string) -> ())
            local spec = Menu.normalise({ Title = theme.Title, Tabs = { { Id = id, Label = label, Rows = rows } } })
            local tab = spec.Tabs[1]
            current.handlers[id] = onRow
            Tabs.sync(current, spec)
            Rows(current, tab)
            if current.selected == nil then
                Tabs.show(current, id)
            end
        end,
        open = function()
            setOpen(current, true)
        end,
        close = function()
            setOpen(current, false)
        end,
        selectTab = function(id: string)
            if type(id) == "string" and id ~= "" and current.tabButtons[id] then
                Tabs.show(current, id)
            end
        end,
        theme = theme,
    }

    Help.install(ctx.Config, api.render)
    return api
end

function Ui.Destroy(_ctx: any, _api: any)
    local current = state
    if not current then
        return
    end
    -- Give the gamepad back to the game before the screen goes.
    if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(current.gui) then
        GuiService.SelectedObject = nil
    end
    if current.inputConn then
        current.inputConn:Disconnect()
        current.inputConn = nil
    end
    current.gui:Destroy()
    state = nil
end

return Ui
