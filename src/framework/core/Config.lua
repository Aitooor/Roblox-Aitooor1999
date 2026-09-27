--!strict
-- Config resolution for a capability: capability defaults < game overrides.

local Config = {}

function Config.resolve(defaults: { [string]: any }, overrides: { [string]: any }?): { [string]: any }
    local resolved = table.clone(defaults)
    if overrides then
        for key, value in pairs(overrides) do
            resolved[key] = value
        end
    end
    return resolved
end

return Config
