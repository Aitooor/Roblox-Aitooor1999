--!strict
-- AssetKit/server/Cache: manages ServerStorage/AssetCache and loads/caches
-- sanitized Model templates via InsertService:LoadAsset.

local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Registry = require(ReplicatedStorage.Framework.Capability.AssetKit.Registry)
local Sanitizer = require(script.Parent.Sanitizer)

local Cache = {}

function Cache.ensureFolder(): Folder
    local existing = ServerStorage:FindFirstChild("AssetCache")
    if existing ~= nil and existing:IsA("Folder") then
        return existing
    end
    local folder = Instance.new("Folder")
    folder.Name = "AssetCache"
    folder.Parent = ServerStorage
    return folder
end

function Cache.loadTemplate(cacheFolder: Folder, resolved: any, key: string): Model?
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

    local model = Sanitizer.prepareModel(loaded, key, resolved.Anchored, resolved.CanCollide)
    model.Parent = cacheFolder
    return model
end

return Cache
