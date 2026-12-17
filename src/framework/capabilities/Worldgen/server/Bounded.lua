--!strict
-- Bounded mode: one central arena in the chosen style plus its islands.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local HELPERS = require(script.Parent.Helpers)
local Platform = require(script.Parent.Platform)
local newPart = require(script.Parent.Parts).newPart
local buildDungeonArena = require(script.Parent.Dungeon)
local buildCandyArena = require(script.Parent.Candy)
local buildCyberArena = require(script.Parent.Cyber)
local buildVolcanoArena = require(script.Parent.Volcano)

local GRASS = Platform.GRASS
local buildPlatform = Platform.buildPlatform

local function styleFrom(spec: any): string
    local style = if type(spec) == "table" then spec.Style else nil
    if type(style) == "string" and style ~= "" then
        return style
    end
    return "Meadow"
end

local function hideDefaultSpawn(spawn: SpawnLocation)
    spawn.Transparency = 1
    spawn.CanCollide = false
    for _, child in ipairs(spawn:GetChildren()) do
        if child:IsA("Decal") then
            child:Destroy()
        end
    end
end

local function buildBounded(spec: any, seed: number): (Layout.Area, Folder)
    local area = Layout.bounded(spec, seed, HELPERS)
    local folder = Instance.new("Folder")
    folder.Name = "World"
    folder.Parent = Workspace

    local style = styleFrom(spec)
    local topY = area.Spawn.Y

    if style == "Dungeon" then
        buildDungeonArena(folder, area, topY)
    elseif style == "Candy" then
        buildCandyArena(folder, area, topY)
    elseif style == "Cyber" then
        buildCyberArena(folder, area, topY)
    elseif style == "Volcano" then
        buildVolcanoArena(folder, area, topY)
    else
        newPart(
            folder,
            "Central",
            Vector3.new(area.Central.Radius * 2, area.Central.Height, area.Central.Radius * 2),
            Vector3.new(0, topY - area.Central.Height / 2, 0),
            GRASS,
            Enum.Material.Grass
        )
    end
    for index, island in ipairs(area.Islands) do
        buildPlatform(folder, island, `Island{index}`, area.Seed)
    end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Spawn"
    spawn.Anchored = true
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.Position = Vector3.new(area.Spawn.X, area.Spawn.Y, area.Spawn.Z)
    hideDefaultSpawn(spawn)
    spawn.Parent = folder

    return area, folder
end

return buildBounded
