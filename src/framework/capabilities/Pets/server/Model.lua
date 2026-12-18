--!strict
-- The AssetKit 3D companion, used when the kit has a model for the pet.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Framework.Capability.Pets.Catalog)
local Types = require(script.Parent.Types)

local Model = {}

local function hasAsset(config: any, key: string): boolean
    if type(config) ~= "table" or type(config.AssetKit) ~= "table" or type(config.AssetKit.Models) ~= "table" then
        return false
    end
    return config.AssetKit.Models[key] ~= nil
end

function Model.fromKit(env: Types.Env, player: Player, pet: Catalog.Pet, start: CFrame?): Types.Companion?
    local kit = env.assetKit
    if not kit or type(kit.spawn) ~= "function" then
        return nil
    end
    local key = if hasAsset(env.kitConfig, pet.Id) then pet.Id elseif hasAsset(env.kitConfig, "Pet") then "Pet" else nil
    if not key then
        return nil
    end
    local custom = kit.spawn(key, start, env.folder)
    if custom == nil then
        return nil
    end
    custom.Name = `Pet_{player.UserId}`
    return {
        model = custom,
        body = nil,
        leftEye = nil,
        rightEye = nil,
        isCustomModel = true,
        pet = pet,
        currentCFrame = start,
    }
end

return Model
