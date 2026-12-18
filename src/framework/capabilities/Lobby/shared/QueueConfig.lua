--!strict
-- Lobby queue configuration schema, defaults, and validation.

export type Config = {
    MinPlayers: number,
    MaxPlayers: number,
    CountdownSeconds: number,
    RequireAllReady: boolean,
}

local DEFAULTS: Config = {
    MinPlayers = 2,
    MaxPlayers = 12,
    CountdownSeconds = 5,
    RequireAllReady = false,
}

local QueueConfig = {}

local function positiveInt(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 1 then
        return math.floor(value)
    end
    return fallback
end

local function nonNegativeNumber(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 0 then
        return value
    end
    return fallback
end

function QueueConfig.resolve(config: any): Config
    local raw = if type(config) == "table" then config.Lobby else nil
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    local minPlayers = positiveInt(raw.MinPlayers, DEFAULTS.MinPlayers)
    local maxPlayers = math.max(minPlayers, positiveInt(raw.MaxPlayers, DEFAULTS.MaxPlayers))
    return {
        MinPlayers = minPlayers,
        MaxPlayers = maxPlayers,
        CountdownSeconds = nonNegativeNumber(raw.CountdownSeconds, DEFAULTS.CountdownSeconds),
        RequireAllReady = if type(raw.RequireAllReady) == "boolean"
            then raw.RequireAllReady
            else DEFAULTS.RequireAllReady,
    }
end

return QueueConfig
