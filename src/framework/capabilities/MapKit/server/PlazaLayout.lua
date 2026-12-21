--!strict
-- PlazaLayout: spawns a reusable collection of grounded stalls from a pure spec list.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PrefabSpec = require(ReplicatedStorage.Framework.Capability.MapKit.PrefabSpec)
local StallBuilder = require(script.Parent.StallBuilder)

local PlazaLayout = {}

function PlazaLayout.buildStalls(rawStalls: any, parent: Instance?): Folder
    local host = if parent then parent else Workspace
    local existing = host:FindFirstChild("MapKitStalls")
    if existing and existing:IsA("Folder") then
        existing:ClearAllChildren()
    else
        local folder = Instance.new("Folder")
        folder.Name = "MapKitStalls"
        folder.Parent = host
        existing = folder
    end

    local specs = PrefabSpec.normaliseList(rawStalls)
    for _, spec in specs do
        StallBuilder.build(spec, existing :: Instance)
    end
    return existing :: Folder
end

return PlazaLayout
