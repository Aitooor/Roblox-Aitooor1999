--!strict
-- Validation and normalisation helpers for Environment lighting specs.

local SpecTypes = require("./SpecTypes")

local SpecValidator = {}

function SpecValidator.channels(value: any, fallback: { number }, label: string): { number }
    if value == nil then
        return table.clone(fallback)
    end
    if type(value) ~= "table" or #value ~= 3 then
        error(`{label} must be three channels`, 3)
    end
    for index = 1, 3 do
        local channel = value[index]
        if type(channel) ~= "number" or channel < 0 or channel > 255 then
            error(`{label} channels must be numbers between 0 and 255`, 3)
        end
    end
    return { value[1], value[2], value[3] }
end

function SpecValidator.number(value: any, fallback: number, label: string, minimum: number, maximum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value < minimum or value > maximum then
        error(`{label} must be a number between {minimum} and {maximum}`, 3)
    end
    return value
end

function SpecValidator.palette(configured: any, fallback: SpecTypes.Palette, label: string): SpecTypes.Palette
    if configured == nil then
        return fallback
    end
    if type(configured) ~= "table" then
        error(`{label} must be a table`, 3)
    end
    return {
        ClockTime = SpecValidator.number(configured.ClockTime, fallback.ClockTime, `{label}.ClockTime`, 0, 24),
        Ambient = SpecValidator.channels(configured.Ambient, fallback.Ambient, `{label}.Ambient`),
        Atmosphere = SpecValidator.channels(configured.Atmosphere, fallback.Atmosphere, `{label}.Atmosphere`),
        Density = SpecValidator.number(configured.Density, fallback.Density, `{label}.Density`, 0, 1),
    }
end

return SpecValidator
