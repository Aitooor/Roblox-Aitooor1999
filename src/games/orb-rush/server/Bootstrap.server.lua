--!strict
-- OrbRush server host. While the capability boot is broken in a live server, this file does two
-- things: it reports the failure (a DataStore is the only channel readable from outside, since a
-- Roblox server gives no logs) and it builds the world itself from the **pure** modules the
-- Worldgen capability uses.
--
-- The pure modules load fine where the capability parts do not, so the world can exist even while
-- the rest of the framework cannot boot. TEMPORARY: once `Capability.assemble` loads in a live
-- server again, this file goes back to being three lines.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Game = require(ReplicatedStorage.Games.OrbRush.Game)
local Runner = require(ServerScriptService.Framework.Platform.Runner)
local Layout = require(ReplicatedStorage.Framework.Capabilities.Worldgen.Layout)
local Chunks = require(ReplicatedStorage.Framework.Capabilities.Worldgen.Chunks)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local DEFAULT_SEED = 20260927
local GRASS = Color3.fromRGB(96, 156, 84)
local HELPERS = { hash = Util.hash, rng = Util.rng, key = Chunks.key }

-- The same geometry the Worldgen capability builds, kept here so the world survives a boot that
-- cannot load its parts.
local function buildWorld(): { [string]: any }
    local spec = if type(Game.Config) == "table" then Game.Config.Worldgen else nil
    if type(spec) ~= "table" then
        return { Ok = false, Why = "no Worldgen config" }
    end

    local folder = Instance.new("Folder")
    folder.Name = "World"
    folder.Parent = workspace

    local function platform(part: any, name: string)
        local built = Instance.new("Part")
        built.Name = name
        built.Anchored = true
        built.Size = Vector3.new(part.Radius * 2, part.Height, part.Radius * 2)
        built.Position = Vector3.new(part.X, part.Y, part.Z)
        built.Color = GRASS
        built.Material = Enum.Material.Grass
        built.TopSurface = Enum.SurfaceType.Smooth
        built.BottomSurface = Enum.SurfaceType.Smooth
        built.Parent = folder
    end

    local count = 0
    local spawnAt = Vector3.new(0, 8, 0)

    if spec.Mode == "Bounded" then
        local area = Layout.bounded(spec, DEFAULT_SEED, HELPERS)
        platform({
            Radius = area.Central.Radius,
            Height = area.Central.Height,
            X = 0,
            Y = area.Spawn.Y - area.Central.Height / 2,
            Z = 0,
        }, "Central")
        count += 1
        for index, island in ipairs(area.Islands) do
            platform(island, `Island{index}`)
            count += 1
        end
        spawnAt = Vector3.new(area.Spawn.X, area.Spawn.Y, area.Spawn.Z)
    else
        local plan = Layout.chunk(spec, DEFAULT_SEED, 0, 0, HELPERS)
        for index, entry in ipairs(plan.Platforms) do
            platform(entry, `Platform{index}`)
            count += 1
        end
        if plan.Spawn then
            spawnAt = Vector3.new(plan.Spawn.X, plan.Spawn.Y, plan.Spawn.Z)
        end
    end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Spawn"
    spawn.Anchored = true
    spawn.Size = Vector3.new(8, 1, 8)
    spawn.Position = spawnAt
    spawn.Parent = folder

    return { Ok = true, Platforms = count, Spawn = `{spawnAt.X},{spawnAt.Y},{spawnAt.Z}` }
end

local record: { [string]: any } = {
    PlaceId = game.PlaceId,
    JobId = game.JobId,
    When = os.time(),
    Declared = #Game.Capabilities,
}

-- The world first: whatever the boot does, there is ground under the first player.
record.World = buildWorld()

local ok, runner = pcall(Runner.startServer, Game)
record.BootOk = ok
if not ok then
    record.BootError = tostring(runner)
end

local okWrite, err = pcall(function()
    DataStoreService:GetDataStore("FrameworkDiag_v1"):SetAsync("boot_last", record)
end)
if not okWrite then
    warn(`boot record not written: {err}`)
end
