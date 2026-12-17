--!strict
-- AssetKit (server): loads Creator Store models via InsertService:LoadAsset (pcall-wrapped),
-- caches sanitized templates under ServerStorage/AssetCache, strips all script descendants,
-- normalizes Anchored/CanCollide, and exposes spawn(key, cframe, parent): Model?.

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Registry = require(ReplicatedStorage.Framework.Capability.AssetKit.Registry)

local AssetKit = { Id = "AssetKit" }

local function stripScripts(root: Instance)
    for _, desc in ipairs(root:GetDescendants()) do
        if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("ModuleScript") then
            desc:Destroy()
        end
    end
end

local function normalizePhysics(root: Instance, anchored: boolean, canCollide: boolean)
    if root:IsA("BasePart") then
        root.Anchored = anchored
        root.CanCollide = canCollide
    end
    for _, desc in ipairs(root:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.Anchored = anchored
            desc.CanCollide = canCollide
        end
    end
end

local function ensureCacheFolder(): Folder
    local existing = ServerStorage:FindFirstChild("AssetCache")
    if existing ~= nil and existing:IsA("Folder") then
        return existing
    end
    local folder = Instance.new("Folder")
    folder.Name = "AssetCache"
    folder.Parent = ServerStorage
    return folder
end

local function prepareModel(container: Model, key: string, anchored: boolean, canCollide: boolean): Model
    stripScripts(container)

    local model: Model = container
    local children = container:GetChildren()
    if #children == 1 and children[1]:IsA("Model") then
        local inner = children[1] :: Model
        inner.Parent = nil
        container:Destroy()
        model = inner
    end

    model.Name = key
    normalizePhysics(model, anchored, canCollide)
    return model
end

function AssetKit.Init(ctx: any): any
    local resolved = Registry.resolve(ctx.Config)
    local cacheFolder = ensureCacheFolder()

    local function loadTemplate(key: string): Model?
        local assetId = Registry.getAssetId(resolved, key)
        if assetId == nil then
            return nil
        end

        local cached = cacheFolder:FindFirstChild(key)
        if cached ~= nil and cached:IsA("Model") then
            return cached
        end

        local ok, loaded = pcall(function()
            return InsertService:LoadAsset(assetId)
        end)
        if not ok or loaded == nil or not loaded:IsA("Model") then
            return nil
        end

        local model = prepareModel(loaded, key, resolved.Anchored, resolved.CanCollide)
        model.Parent = cacheFolder
        return model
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
