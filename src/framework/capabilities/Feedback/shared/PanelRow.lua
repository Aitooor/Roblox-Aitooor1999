--!strict
-- Pure row spec: validates a single HUD row and fills its defaults.
-- No Roblox API: colours are plain { r, g, b } triples.

local PanelRow = {}

export type Row = {
    Id: string,
    Label: string,
    Color: { number },
    Size: number,
}

local DEFAULT_COLOR = { 230, 236, 255 }
local DEFAULT_SIZE = 18

local function normaliseColor(value: any, id: string): { number }
    if value == nil then
        return table.clone(DEFAULT_COLOR)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`row {id}: Color must be three channels`, 4)
    end
    for channel = 1, 3 do
        local component = value[channel]
        if type(component) ~= "number" or component < 0 or component > 255 then
            error(`row {id}: Color channels must be numbers between 0 and 255`, 4)
        end
    end
    return { value[1], value[2], value[3] }
end

function PanelRow.normalise(row: any, index: number): Row
    if type(row) ~= "table" then
        error(`row #{index} must be a table`, 3)
    end
    local id = row.Id
    if type(id) ~= "string" or id == "" then
        error(`row #{index} needs a non-empty Id`, 3)
    end

    local label = row.Label
    if label == nil then
        label = id
    elseif type(label) ~= "string" then
        error(`row {id}: Label must be a string`, 3)
    end

    local size = row.Size
    if size == nil then
        size = DEFAULT_SIZE
    elseif type(size) ~= "number" or size <= 0 then
        error(`row {id}: Size must be a positive number`, 3)
    end

    return {
        Id = id,
        Label = label,
        Color = normaliseColor(row.Color, id),
        Size = size,
    }
end

return PanelRow
