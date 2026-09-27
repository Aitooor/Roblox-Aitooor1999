--!strict
-- Pure HUD stat list: what the panel shows and where each number comes from. Pure,
-- so a stat nobody produces is caught when the config is read.

local Stats = {}

export type Stat = {
    Id: string,
    Source: string,
    Counter: string,
}

local SOURCES: { [string]: boolean } = { Economy = true, Progress = true }

function Stats.normalise(config: any): { Stat }
    local configured = if type(config) == "table" then config.Hud else nil
    if configured ~= nil and type(configured) ~= "table" then
        error("config.Hud must be a table", 2)
    end
    configured = configured or {}

    local list = configured.Stats
    if list == nil then
        return {}
    end
    if type(list) ~= "table" then
        error("Hud.Stats must be a list", 2)
    end

    local statList = list :: { any }
    local seen: { [string]: boolean } = {}
    local result: { Stat } = {}
    for index, entry in ipairs(statList) do
        if type(entry) ~= "table" then
            error(`stat #{index} must be a table`, 2)
        end
        local id = entry.Id
        if type(id) ~= "string" or id == "" then
            error(`stat #{index} needs an id`, 2)
        end
        if seen[id] then
            error(`two stats share the id {id}`, 2)
        end
        seen[id] = true

        local source = entry.Source
        if type(source) ~= "string" or not SOURCES[source] then
            error(`stat {id}: Source must be "Economy" or "Progress"`, 2)
        end

        local counter = entry.Counter
        if counter ~= nil and (type(counter) ~= "string" or counter == "") then
            error(`stat {id}: Counter must be a non-empty string`, 2)
        end

        table.insert(result, {
            Id = id,
            Source = source,
            Counter = if type(counter) == "string" then counter else id,
        })
    end
    return result
end

function Stats.values(stats: { Stat }, coins: number, counters: { [string]: number }): { [string]: number }
    local values: { [string]: number } = {}
    for _, stat in ipairs(stats) do
        if stat.Source == "Economy" then
            values[stat.Id] = coins
        else
            values[stat.Id] = counters[stat.Counter] or 0
        end
    end
    return values
end

-- True when the client would see something different.
function Stats.changed(before: { [string]: number }, after: { [string]: number }): boolean
    for id, value in pairs(after) do
        if before[id] ~= value then
            return true
        end
    end
    for id in pairs(before) do
        if after[id] == nil then
            return true
        end
    end
    return false
end

return Stats
