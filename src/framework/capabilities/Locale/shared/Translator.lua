--!strict
-- Pure multi-language dictionary parser and formatter (no Roblox APIs).

local Translator = {}

export type Table = {
    languages: { string },
    dict: { [string]: { string } },
    id: number,
}

function Translator.parse(source: string, languages: { string }, initialId: number?): Table
    local count = #languages
    local dict: { [string]: { string } } = {}
    for _, row in ipairs(string.split(source, "\n")) do
        local parts = string.split(row, "|")
        if #parts == count then
            dict[parts[1]] = parts
        end
    end
    local id = if initialId and initialId >= 1 and initialId <= count then initialId else 1
    return {
        languages = table.clone(languages),
        dict = dict,
        id = id,
    }
end

function Translator.translate(tbl: Table, key: string, arg: any?): string
    local entry = tbl.dict[key]
    local value = if entry then entry[tbl.id] or key else key
    if arg ~= nil then
        local formatted = string.gsub(value, "%%s", function()
            return tostring(arg)
        end)
        return formatted
    end
    return value
end

function Translator.cycle(tbl: Table): number
    tbl.id = tbl.id % #tbl.languages + 1
    return tbl.id
end

function Translator.languageForLocale(localeId: string, codes: { string }): number
    local prefix = string.sub(string.lower(localeId), 1, 2)
    for index, code in ipairs(codes) do
        if string.lower(code) == prefix then
            return index
        end
    end
    return 1
end

return Translator
