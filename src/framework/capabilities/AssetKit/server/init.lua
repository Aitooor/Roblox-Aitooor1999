--!strict
-- AssetKit (server): loads Creator Store models via InsertService:LoadAsset (pcall-wrapped),
-- caches sanitized templates under ServerStorage/AssetCache, strips all script descendants,
-- normalizes Anchored/CanCollide, and exposes spawn(key, cframe, parent): Model?.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Registry = require(ReplicatedStorage.Framework.Capability.AssetKit.Registry)
local Cache = require(script.Cache)

local AssetKit = { Id = "AssetKit" }

function AssetKit.Init(ctx: any): any
    local resolved = Registry.resolve(ctx.Config)
    local cacheFolder = Cache.ensureFolder()

    local function loadTemplate(key: string): Model?
        return Cache.loadTemplate(cacheFolder, resolved, key)
    end

    local function spawn(key: string, cframe: CFrame?, parent: Instance?): Model?
        if type(key) ~= "string" or key == "" then
            return nil
        end

        local template = loadTemplate(key)
        if template == nil then
            return nil
        end

        local clone = template:Clone()
        if cframe ~= nil then
            clone:PivotTo(cframe)
        end
        clone.Parent = if parent ~= nil then parent else Workspace
        return clone
    end

    return {
        registry = resolved,
        preload = loadTemplate,
        spawn = spawn,
    }
end

return AssetKit
