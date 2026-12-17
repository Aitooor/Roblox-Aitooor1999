--!strict
-- Reads and validates the Collectables settings.

local Settings = {}

function Settings.from(config: any): any
    if type(config) == "table" and type(config.Collectables) == "table" then
        return config.Collectables
    end
    return {}
end

function Settings.number(value: any, fallback: number, label: string, minimum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < minimum then
        error(`{label} must be a number of at least {minimum}`, 2)
    end
    return value
end

function Settings.seed(settings: any): number
    return Settings.number(settings.Seed, 20260927, "Collectables.Seed", 0)
end

function Settings.animation(settings: any): (number, number)
    return Settings.number(settings.AnimationSeconds, 0.1, "AnimationSeconds", 0.03),
        Settings.number(settings.AnimationRadius, 200, "AnimationRadius", 1)
end

return Settings
