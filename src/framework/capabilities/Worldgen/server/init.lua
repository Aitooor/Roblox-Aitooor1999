--!strict
-- Worldgen (server): turns a pure plan into anchored Instances. Infinite mode keeps
-- the chunks around the players built (within a per-sweep budget) and unloads the
-- rest; bounded mode builds the area once. It also **publishes** what it generates
-- (`platforms`, `built` and `removed`), so another capability can put things in the
-- world without reaching into this one.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Chunks = require(ReplicatedStorage.Framework.Capability.Worldgen.Chunks)
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local Worldgen = { Id = "Worldgen" }

local DEFAULT_SEED = 20260927
local BUILDS_PER_SWEEP = 4
local SWEEP_SECONDS = 1

local GRASS = Color3.fromRGB(96, 156, 84)
local BARK = Color3.fromRGB(110, 76, 48)
local LEAVES = Color3.fromRGB(70, 150, 80)

local HELPERS: Layout.Helpers = { hash = Util.hash, rng = Util.rng, key = Chunks.key }

-- Published to whatever wants to live in the world. Fired with the plan, so a
-- listener never has to recompute it.
local built = Signal.new()
local removed = Signal.new()

type LiveChunk = {
    folder: Folder,
    cx: number,
    cz: number,
    platforms: { Layout.Platform },
}

-- Tells listeners a chunk is ready. Called *outside* any pcall, so a subscriber
-- that throws can never turn a successful build into an untracked, retried one.
local function publish(cx: number, cz: number, platforms: { Layout.Platform })
    built:fire(cx, cz, platforms)
end

local function newPart(
    parent: Instance,
    name: string,
    size: Vector3,
    position: Vector3,
    color: Color3,
    material: Enum.Material?
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = size
    part.Position = position
    part.Color = color
    part.Material = material or Enum.Material.Grass
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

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

local function buildDungeonArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local floorColor = Color3.fromRGB(44, 42, 54)
    local trimColor = Color3.fromRGB(76, 66, 88)
    local wallColor = Color3.fromRGB(36, 34, 46)
    local accentColor = Color3.fromRGB(255, 110, 72)

    local floor = newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        floorColor,
        Enum.Material.Cobblestone
    )
    floor.Name = "Central"

    -- Glowing spawn rune disc flush with the floor.
    local rune = Instance.new("Part")
    rune.Name = "SpawnRune"
    rune.Shape = Enum.PartType.Cylinder
    rune.Anchored = true
    rune.CanCollide = false
    rune.Size = Vector3.new(0.15, 14, 14)
    rune.CFrame = CFrame.new(0, topY + 0.08, 0) * CFrame.Angles(0, 0, math.rad(90))
    rune.Material = Enum.Material.Neon
    rune.Color = accentColor
    rune.Transparency = 0.55
    rune.Parent = folder

    -- Perimeter walls with battlements so the arena feels enclosed and readable.
    local wallHeight = 14
    local wallThick = 4
    local span = r * 2 + wallThick * 2
    local wallConfigs = {
        { Vector3.new(span, wallHeight, wallThick), Vector3.new(0, topY + wallHeight / 2, -r - wallThick / 2) },
        { Vector3.new(span, wallHeight, wallThick), Vector3.new(0, topY + wallHeight / 2, r + wallThick / 2) },
        { Vector3.new(wallThick, wallHeight, r * 2), Vector3.new(-r - wallThick / 2, topY + wallHeight / 2, 0) },
        { Vector3.new(wallThick, wallHeight, r * 2), Vector3.new(r + wallThick / 2, topY + wallHeight / 2, 0) },
    }
    for i, cfg in ipairs(wallConfigs) do
        newPart(folder, `Wall{i}`, cfg[1], cfg[2], wallColor, Enum.Material.Slate)
    end

    -- 8 perimeter braziers with warm fire and point lights.
    local brazierRing = r - 3
    for i = 0, 7 do
        local angle = (i / 8) * math.pi * 2
        local bx = math.cos(angle) * brazierRing
        local bz = math.sin(angle) * brazierRing
        newPart(
            folder,
            `BrazierBase{i}`,
            Vector3.new(3.2, 3.5, 3.2),
            Vector3.new(bx, topY + 1.75, bz),
            trimColor,
            Enum.Material.Slate
        )
        local ember = newPart(
            folder,
            `BrazierFire{i}`,
            Vector3.new(2.0, 1.0, 2.0),
            Vector3.new(bx, topY + 3.8, bz),
            accentColor,
            Enum.Material.Neon
        )
        local fire = Instance.new("Fire")
        fire.Heat = 6
        fire.Size = 4
        fire.Color = Color3.fromRGB(255, 130, 60)
        fire.SecondaryColor = Color3.fromRGB(255, 220, 120)
        fire.Parent = ember

        local light = Instance.new("PointLight")
        light.Color = Color3.fromRGB(255, 155, 95)
        light.Range = 36
        light.Brightness = 2.2
        light.Parent = ember
    end

    -- 4 symmetrical stone cover pillars for Archero-style kiting.
    local pillarOffset = math.max(14, math.floor(r * 0.42))
    local offsets = {
        { pillarOffset, pillarOffset },
        { -pillarOffset, pillarOffset },
        { pillarOffset, -pillarOffset },
        { -pillarOffset, -pillarOffset },
    }
    for i, pos in ipairs(offsets) do
        newPart(
            folder,
            `Pillar{i}`,
            Vector3.new(5, 11, 5),
            Vector3.new(pos[1], topY + 5.5, pos[2]),
            trimColor,
            Enum.Material.Slate
        )
        local band = newPart(
            folder,
            `PillarBand{i}`,
            Vector3.new(5.3, 0.8, 5.3),
            Vector3.new(pos[1], topY + 3.5, pos[2]),
            accentColor,
            Enum.Material.Neon
        )
        band.CanCollide = false
    end
end

local function buildPlatform(parent: Instance, platform: Layout.Platform, name: string, seed: number)
    newPart(
        parent,
        name,
        Vector3.new(platform.Radius * 2, platform.Height, platform.Radius * 2),
        Vector3.new(platform.X, platform.Y, platform.Z),
        GRASS
    )

    local random = Util.rng(Util.hash(seed, math.floor(platform.X), math.floor(platform.Z)))
    for tree = 1, platform.Trees do
        local angle = random() * math.pi * 2
        local distance = random() * platform.Radius * 0.7
        local x = platform.X + math.cos(angle) * distance
        local z = platform.Z + math.sin(angle) * distance
        newPart(
            parent,
            `${name}Trunk{tree}`,
            Vector3.new(2, 10, 2),
            Vector3.new(x, platform.Y + platform.Height / 2 + 5, z),
            BARK
        )
        newPart(
            parent,
            `${name}Leaves{tree}`,
            Vector3.new(8, 8, 8),
            Vector3.new(x, platform.Y + platform.Height / 2 + 12, z),
            LEAVES
        )
    end
end

local function buildChunk(plan: Layout.ChunkPlan): Folder
    local folder = Instance.new("Folder")
    folder.Name = plan.Key
    folder:SetAttribute("ChunkX", plan.X)
    folder:SetAttribute("ChunkZ", plan.Z)
    folder.Parent = Workspace

    for index, platform in ipairs(plan.Platforms) do
        buildPlatform(folder, platform, `Platform{index}`, plan.Seed)
    end

    if plan.Spawn then
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "Spawn"
        spawn.Anchored = true
        spawn.Size = Vector3.new(8, 1, 8)
        spawn.Position = Vector3.new(plan.Spawn.X, plan.Spawn.Y, plan.Spawn.Z)
        spawn.Parent = folder
    end

    return folder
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
    else
        local floorColor = GRASS
        local floorMat = Enum.Material.Grass
        if style == "Cyber" then
            floorColor = Color3.fromRGB(22, 28, 48)
            floorMat = Enum.Material.SmoothPlastic
        elseif style == "Candy" then
            floorColor = Color3.fromRGB(122, 212, 134)
            floorMat = Enum.Material.SmoothPlastic
        end
        newPart(
            folder,
            "Central",
            Vector3.new(area.Central.Radius * 2, area.Central.Height, area.Central.Radius * 2),
            Vector3.new(0, topY - area.Central.Height / 2, 0),
            floorColor,
            floorMat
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

local function seedFrom(spec: any): number
    local configured = if type(spec) == "table" then spec.Seed else nil
    if configured == nil then
        return DEFAULT_SEED
    end
    if type(configured) ~= "number" or configured ~= configured then
        error("Worldgen.Seed must be a number", 2)
    end
    return configured
end

function Worldgen.Init(ctx: any): any
    local spec = if type(ctx.Config) == "table" then ctx.Config.Worldgen else nil
    local seed = seedFrom(spec)

    if Layout.mode(spec) == "Bounded" then
        local area, folder = buildBounded(spec, seed)
        -- A bounded world is one plan, published like a chunk, so a listener needs no
        -- special case for the mode. The spawn disc is ground the player stands on, so it
        -- grows pickups like any other platform: a world whose only orbs sit on unreachable
        -- islands is a world with no game in it.
        local ground: { Layout.Platform } = {
            {
                X = 0,
                Y = area.Spawn.Y - area.Central.Height / 2,
                Z = 0,
                Radius = area.Central.Radius,
                Height = area.Central.Height,
                Trees = 0,
            },
        }
        for _, island in ipairs(area.Islands) do
            table.insert(ground, island)
        end
        publish(0, 0, ground)
        return {
            mode = "Bounded",
            chunks = {},
            world = folder,
            running = true,
            built = built,
            removed = removed,
            key = Chunks.key,
            platforms = function(): { Layout.Platform }
                return ground
            end,
            -- Everything already built, so a listener that arrives late can catch up.
            live = function(): { { cx: number, cz: number, platforms: { Layout.Platform } } }
                return { { cx = 0, cz = 0, platforms = ground } }
            end,
        }
    end

    -- Resolve (and validate) the spec here, so an impossible world is reported at
    -- boot instead of killing the streaming loop later.
    Layout.settings(spec)

    -- Build the spawn chunk before any player exists, so a joining character always
    -- lands on a platform and the SpawnLocation is already in the place.
    local chunks: { [string]: LiveChunk } = {}
    local origin = Layout.chunk(spec, seed, 0, 0, HELPERS)
    chunks[origin.Key] = { folder = buildChunk(origin), cx = 0, cz = 0, platforms = origin.Platforms }
    publish(0, 0, origin.Platforms)

    return {
        mode = "Infinite",
        spec = spec,
        seed = seed,
        chunks = chunks,
        running = true,
        built = built,
        removed = removed,
        -- The key format belongs here, so a listener never rebuilds it by hand.
        key = Chunks.key,
        platforms = function(cx: number, cz: number): { Layout.Platform }
            return Layout.chunk(spec, seed, cx, cz, HELPERS).Platforms
        end,
        -- Everything already built, so a listener that arrives late can catch up.
        live = function(): { { cx: number, cz: number, platforms: { Layout.Platform } } }
            local live: { { cx: number, cz: number, platforms: { Layout.Platform } } } = {}
            for _, record in pairs(chunks) do
                live[#live + 1] = { cx = record.cx, cz = record.cz, platforms = record.platforms }
            end
            return live
        end,
    }
end

function Worldgen.Start(ctx: any, api: any)
    if api.mode ~= "Infinite" then
        return
    end

    local spec = api.spec
    local chunks = api.chunks
    local resolved = Layout.settings(spec)
    local chunkSize = resolved.ChunkSize
    local viewChunks = resolved.ViewChunks
    local log = ctx.Logger

    task.spawn(function()
        while api.running do
            local wanted: { [string]: boolean } = {}
            local queue: { Chunks.Coord } = {}

            local players = Players:GetPlayers()
            -- While nobody is in the server, nothing is unloaded: the spawn chunk exists for the
            -- player who has not arrived yet, and the sweep would otherwise delete the ground
            -- under their feet before they ever land on it.
            local hasPlayers = #players > 0

            for _, player in ipairs(players) do
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    local centre = Chunks.of(root.Position.X, root.Position.Z, chunkSize)
                    for _, coord in ipairs(Chunks.around(centre.X, centre.Z, viewChunks)) do
                        local key = Chunks.key(coord.X, coord.Z)
                        if not wanted[key] then
                            wanted[key] = true
                            table.insert(queue, coord)
                        end
                    end
                end
            end

            -- Build a bounded slice per sweep so a crowded server never stalls.
            local builds = 0
            for _, coord in ipairs(queue) do
                if builds >= BUILDS_PER_SWEEP then
                    break
                end
                local key = Chunks.key(coord.X, coord.Z)
                if not chunks[key] then
                    local plan = Layout.chunk(spec, api.seed, coord.X, coord.Z, HELPERS)
                    local ok, folder = pcall(buildChunk, plan)
                    if ok then
                        chunks[key] = { folder = folder, cx = coord.X, cz = coord.Z, platforms = plan.Platforms }
                        -- Published after the build is safely tracked.
                        publish(coord.X, coord.Z, plan.Platforms)
                    elseif log then
                        log:error(`chunk {key} failed to build: {folder}`)
                    end
                    builds += 1
                end
            end

            -- Unload what no player is near any more, telling listeners first so they
            -- can take their own things with it. The rule lives in `Chunks.toUnload`, so the
            -- "nobody is here" case is a tested fact and not a line of carelessness.
            local live_keys: { string } = {}
            for key in pairs(chunks) do
                table.insert(live_keys, key)
            end
            for _, key in ipairs(Chunks.toUnload(live_keys, wanted, hasPlayers)) do
                local live = chunks[key]
                if live then
                    removed:fire(live.cx, live.cz)
                    live.folder:Destroy()
                    chunks[key] = nil
                end
            end

            task.wait(SWEEP_SECONDS)
        end
    end)
end

function Worldgen.Destroy(_ctx: any, api: any)
    api.running = false
    if api.world then
        api.world:Destroy()
    end
    for key, live in pairs(api.chunks) do
        -- Told before it goes, so a follower takes its own things with it.
        removed:fire(live.cx, live.cz)
        live.folder:Destroy()
        api.chunks[key] = nil
    end
end

return Worldgen
