--!strict
-- Pure panel spec: validates the HUD's title and rows and fills their defaults.
-- No Roblox API: colours are plain { r, g, b } triples.

local PanelRow = require("./PanelRow")

local Panel = {}

export type Row = PanelRow.Row

export type Spec = {
    Title: string,
    Rows: { Row },
}

local DEFAULT_TITLE = "GAME"

function Panel.normalise(spec: any): Spec
    if spec == nil then
        return { Title = DEFAULT_TITLE, Rows = {} }
    end
    if type(spec) ~= "table" then
        error("panel spec must be a table", 2)
    end

    local title = spec.Title
    if title == nil then
        title = DEFAULT_TITLE
    elseif type(title) ~= "string" or title == "" then
        error("panel Title must be a non-empty string", 2)
    end

    local configured = spec.Rows
    if configured == nil then
        configured = {}
    elseif type(configured) ~= "table" then
        error("panel Rows must be a list", 2)
    end

    local rows: { Row } = {}
    local seen: { [string]: boolean } = {}
    local configuredRows = configured :: { any }
    for index, rawRow in ipairs(configuredRows) do
        local row = PanelRow.normalise(rawRow, index)
        if seen[row.Id] then
            error(`duplicate row id: {row.Id}`, 2)
        end
        seen[row.Id] = true
        table.insert(rows, row)
    end

    return { Title = title, Rows = rows }
end

return Panel
