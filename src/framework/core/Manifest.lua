--!strict
-- Validates a game manifest (the composition). Pure: no Roblox API.

local Manifest = {}

export type Raw = {
    Name: any,
    Capabilities: any,
    Config: any?,
}

export type Parsed = {
    name: string,
    capabilities: { string },
    config: { [string]: any },
}

function Manifest.require(manifest: Raw?): Parsed
    if type(manifest) ~= "table" then
        error("game manifest must be a table", 2)
    end
    if type(manifest.Name) ~= "string" or manifest.Name == "" then
        error("game manifest needs a non-empty Name", 2)
    end
    if type(manifest.Capabilities) ~= "table" then
        error("game manifest needs a Capabilities list", 2)
    end

    local capabilities: { string } = {}
    for index, value in ipairs(manifest.Capabilities) do
        if type(value) ~= "string" or value == "" then
            error(`capability #{index} must be a non-empty string`, 2)
        end
        table.insert(capabilities, value)
    end

    local config: { [string]: any } = {}
    if type(manifest.Config) == "table" then
        config = manifest.Config
    end

    return {
        name = manifest.Name,
        capabilities = capabilities,
        config = config,
    }
end

return Manifest
