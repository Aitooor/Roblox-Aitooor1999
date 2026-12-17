--!strict
-- Reads the Feedback section of the game config with defaults.

local DEFAULT_TOASTS = { Capacity = 4, Ttl = 3 }

local Settings = {}

function Settings.from(config: any): any
    local feedback = if type(config) == "table" then config.Feedback else nil
    if type(feedback) ~= "table" then
        return { Title = nil, Rows = nil, Toasts = DEFAULT_TOASTS }
    end
    local toasts = feedback.Toasts
    if type(toasts) ~= "table" then
        toasts = DEFAULT_TOASTS
    end
    return {
        Title = feedback.Title,
        Rows = feedback.Rows,
        Toasts = {
            Capacity = tonumber(toasts.Capacity) or DEFAULT_TOASTS.Capacity,
            Ttl = tonumber(toasts.Ttl) or DEFAULT_TOASTS.Ttl,
        },
    }
end

return Settings
