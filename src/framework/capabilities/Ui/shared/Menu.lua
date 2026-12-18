--!strict
-- Pure menu spec: what the screen shows, with no Roblox API. Each capability builds its own tab's
-- rows from the state the server pushed, and this validates them, so a renderer can trust the shape
-- and never has to guess what a row does.

local MenuTypes = require("./MenuTypes")

local Menu = {}

export type Action = MenuTypes.Action
export type Row = MenuTypes.Row
export type Tab = MenuTypes.Tab
export type Spec = MenuTypes.Spec

Menu.ACTIONS = MenuTypes.ACTIONS
Menu.BUTTONS = MenuTypes.BUTTONS

function Menu.row(value: any): Row
    if type(value) ~= "table" then
        error("a row must be a table", 2)
    end
    local action: any = value.Action
    if action == nil then
        action = "none"
    end
    if not Menu.ACTIONS[action] then
        error(`row {value.Id}: unknown action "{action}"`, 2)
    end

    local enabled = value.Enabled
    if enabled ~= nil and type(enabled) ~= "boolean" then
        error(`row {value.Id}: Enabled must be a boolean`, 2)
    end

    local row: Row = {
        Id = MenuTypes.identifier(value.Id, "a row Id"),
        Label = MenuTypes.text(value.Label, `row {value.Id} Label`, value.Id),
        Value = MenuTypes.text(value.Value, `row {value.Id} Value`),
        Action = action,
        Enabled = enabled == true,
    }
    if row.Action == "none" then
        row.Enabled = false
    end
    return row
end

local function tab(value: any): Tab
    if type(value) ~= "table" then
        error("a tab must be a table", 3)
    end
    local id = MenuTypes.identifier(value.Id, "a tab Id")
    local rows: { Row } = {}
    local seen: { [string]: boolean } = {}
    for _, configured in ipairs(if type(value.Rows) == "table" then value.Rows else {}) do
        local row = Menu.row(configured)
        if seen[row.Id] then
            error(`tab {id}: duplicate row id {row.Id}`, 3)
        end
        seen[row.Id] = true
        table.insert(rows, row)
    end
    return { Id = id, Label = MenuTypes.text(value.Label, `tab {id} Label`, id), Rows = rows }
end

function Menu.normalise(spec: any): Spec
    -- No spec opens an empty menu instead of failing.
    if spec == nil then
        return { Title = "MENU", Tabs = {} }
    end
    if type(spec) ~= "table" then
        error("the menu spec must be a table", 2)
    end

    local tabs: { Tab } = {}
    local seen: { [string]: boolean } = {}
    for _, configured in ipairs(if type(spec.Tabs) == "table" then spec.Tabs else {}) do
        local built = tab(configured)
        if seen[built.Id] then
            error(`duplicate tab id: {built.Id}`, 2)
        end
        seen[built.Id] = true
        table.insert(tabs, built)
    end

    return { Title = MenuTypes.text(spec.Title, "the menu Title", "MENU"), Tabs = tabs }
end

-- Returns one tab's rows by id so the renderer never needs the other tabs.
function Menu.tabOf(spec: Spec, id: string): Tab?
    for _, entry in ipairs(spec.Tabs) do
        if entry.Id == id then
            return entry
        end
    end
    return nil
end

return Menu
