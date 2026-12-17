--!strict
-- Pure AssetKit registry: validates Config.AssetKit.Models ({ [string]: number | string })
-- and resolves asset IDs and physics defaults for headless verification.

local Registry = {}

export type AssetIdMap = { [string]: number }

export type Resolved = {
    Models: AssetIdMap,
    Anchored: boolean,
    CanCollide: boolean,
}

local function isPositiveWhole(n: number): boolean
    return n == n and n > 0 and n < math.huge and n % 1 == 0
end

function Registry.parseAssetId(value: any, label: string?): number
    local name = label or "assetId"
    if type(value) == "number" then
        if not isPositiveWhole(value) then
            error(`{name} must be a positive integer`, 2)
        end
        return value
    end
    if type(value) == "string" then
        local trimmed = string.match(value, "^%s*(.-)%s*$") or ""
        local digits = string.match(trimmed, "^rbxassetid://(%d+)$") or string.match(trimmed, "^(%d+)$")
        if digits == nil then
            error(`{name} must be a numeric ID or rbxassetid:// URI`, 2)
        end
        local parsed = tonumber(digits)
        if parsed == nil or not isPositiveWhole(parsed) then
            error(`{name} must be a positive integer`, 2)
        end
        return parsed
    end
    error(`{name} must be a number or string`, 2)
end

function Registry.resolve(config: any): Resolved
    if config ~= nil and type(config) ~= "table" then
        error("Config must be a table or nil", 2)
    end

    local rawKit = if config ~= nil then config.AssetKit else nil
    if rawKit ~= nil and type(rawKit) ~= "table" then
        error("Config.AssetKit must be a table or nil", 2)
    end

    local anchored = true
    local canCollide = true
    local models: AssetIdMap = {}

    if rawKit ~= nil then
        if rawKit.Anchored ~= nil then
            if type(rawKit.Anchored) ~= "boolean" then
                error("Config.AssetKit.Anchored must be a boolean", 2)
            end
            anchored = rawKit.Anchored
        end
        if rawKit.CanCollide ~= nil then
            if type(rawKit.CanCollide) ~= "boolean" then
                error("Config.AssetKit.CanCollide must be a boolean", 2)
            end
            canCollide = rawKit.CanCollide
        end
        if rawKit.Models ~= nil then
            if type(rawKit.Models) ~= "table" then
                error("Config.AssetKit.Models must be a table", 2)
            end
            for key, rawId in pairs(rawKit.Models) do
                if type(key) ~= "string" or key == "" then
                    error("Config.AssetKit.Models keys must be non-empty strings", 2)
                end
                models[key] = Registry.parseAssetId(rawId, `Config.AssetKit.Models["{key}"]`)
            end
        end
    end

    return {
        Models = models,
        Anchored = anchored,
        CanCollide = canCollide,
    }
end

function Registry.getAssetId(resolved: Resolved, key: string): number?
    if type(key) ~= "string" or key == "" then
        return nil
    end
    return resolved.Models[key]
end

return Registry
