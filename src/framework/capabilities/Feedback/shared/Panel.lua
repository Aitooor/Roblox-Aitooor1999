--!strict
-- Pure panel spec: validates the HUD's title and rows and fills their defaults.
-- No Roblox API: colours are plain { r, g, b } triples.

local Panel = {}

export type Row = {
    Id: string,
    Label: string,
    Color: { number },
    Size: number,
}

export type Spec = {
    Title: string,
    Rows: { Row },
}

local DEFAULT_TITLE = "GAME"
local DEFAULT_COLOR = { 230, 236, 255 }
local DEFAULT_SIZE = 18

local function normaliseColor(value: any, id: string): { number }
    if value == nil then
        return table.clone(DEFAULT_COLOR)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`row {id}: Color must be three channels`, 3)
    end
    for channel = 1, 3 do
        local component = value[channel]
        if type(component) ~= "number" or component < 0 or component > 255 then
            error(`row {id}: Color channels must be numbers between 0 and 255`, 3)
        end
    end
    return { value[1], value[2], value[3] }
end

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
    for index, row in ipairs(configuredRows) do
        if type(row) ~= "table" then
            error(`row #{index} must be a table`, 2)
        end
        local id = row.Id
        if type(id) ~= "string" or id == "" then
            error(`row #{index} needs a non-empty Id`, 2)
        end
        if seen[id] then
            error(`duplicate row id: {id}`, 2)
        end
        seen[id] = true

        local label = row.Label
        if label == nil then
            label = id
        elseif type(label) ~= "string" then
            error(`row {id}: Label must be a string`, 2)
        end

        local size = row.Size
        if size == nil then
            size = DEFAULT_SIZE
        elseif type(size) ~= "number" or size <= 0 then
            error(`row {id}: Size must be a positive number`, 2)
        end

        table.insert(rows, {
            Id = id,
            Label = label,
            Color = normaliseColor(row.Color, id),
            Size = size,
        })
    end

    return { Title = title, Rows = rows }
end

return Panel
