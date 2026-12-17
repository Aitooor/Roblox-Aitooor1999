--!strict
-- Places AssetKit props on platforms when a "Prop" model is configured.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)

local PropSpawn = {}

local function hasModelKey(config: any, key: string): boolean
    if type(config) ~= "table" or type(config.AssetKit) ~= "table" or type(config.AssetKit.Models) ~= "table" then
        return false
    end
    return config.AssetKit.Models[key] ~= nil
end

local function spawnPropsForPlatforms(assetKit: any, parent: Instance, platforms: { Layout.Platform })
    for _, platform in ipairs(platforms) do
        local offset = math.min(18, platform.Radius * 0.45)
        local cframe = CFrame.new(platform.X + offset, platform.Y + platform.Height / 2, platform.Z)
        assetKit.spawn("Prop", cframe, parent)
    end
end

PropSpawn.hasModelKey = hasModelKey
PropSpawn.spawnPropsForPlatforms = spawnPropsForPlatforms

return PropSpawn
