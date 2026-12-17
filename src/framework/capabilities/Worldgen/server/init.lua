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

local function newDecorPart(
    parent: Instance,
    name: string,
    size: Vector3,
    cframe: CFrame,
    color: Color3,
    material: Enum.Material,
    canCollide: boolean
): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.CanCollide = canCollide
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function addBrazier(
    folder: Folder,
    prefix: string,
    x: number,
    topY: number,
    z: number,
    baseColor: Color3,
    emberColor: Color3,
    fireColor: Color3,
    lightColor: Color3
)
    newPart(
        folder,
        `{prefix}Base`,
        Vector3.new(3.2, 3.5, 3.2),
        Vector3.new(x, topY + 1.75, z),
        baseColor,
        Enum.Material.Slate
    )
    newPart(
        folder,
        `{prefix}Rim`,
        Vector3.new(3.8, 0.7, 3.8),
        Vector3.new(x, topY + 3.65, z),
        baseColor,
        Enum.Material.Metal
    )
    local ember = newPart(
        folder,
        `{prefix}Fire`,
        Vector3.new(2.2, 0.9, 2.2),
        Vector3.new(x, topY + 4.0, z),
        emberColor,
        Enum.Material.Neon
    )
    local fire = Instance.new("Fire")
    fire.Heat = 6
    fire.Size = 4
    fire.Color = fireColor
    fire.SecondaryColor = Color3.fromRGB(255, 225, 130)
    fire.Parent = ember

    local light = Instance.new("PointLight")
    light.Color = lightColor
    light.Range = 38
    light.Brightness = 2.2
    light.Parent = ember
end

local function addArticulatedPillar(
    folder: Folder,
    prefix: string,
    x: number,
    topY: number,
    z: number,
    stoneColor: Color3,
    trimColor: Color3,
    glowColor: Color3,
    material: Enum.Material
)
    -- Wide base
    newPart(folder, `{prefix}Base`, Vector3.new(7.0, 1.8, 7.0), Vector3.new(x, topY + 0.9, z), trimColor, material)
    -- Shaft
    newPart(folder, `{prefix}Shaft`, Vector3.new(4.8, 9.2, 4.8), Vector3.new(x, topY + 6.4, z), stoneColor, material)
    -- Glowing rune band
    local band = newPart(
        folder,
        `{prefix}Band`,
        Vector3.new(5.2, 0.9, 5.2),
        Vector3.new(x, topY + 4.4, z),
        glowColor,
        Enum.Material.Neon
    )
    band.CanCollide = false
    -- Capital
    newPart(folder, `{prefix}Capital`, Vector3.new(6.6, 1.6, 6.6), Vector3.new(x, topY + 11.8, z), trimColor, material)
end

local function addPerimeterRing(
    folder: Folder,
    prefix: string,
    radius: number,
    topY: number,
    width: number,
    color: Color3,
    material: Enum.Material
)
    local span = radius * 2
    local y = topY + 0.04
    newDecorPart(folder, `{prefix}N`, Vector3.new(span, 0.08, width), CFrame.new(0, y, -radius), color, material, false)
    newDecorPart(folder, `{prefix}S`, Vector3.new(span, 0.08, width), CFrame.new(0, y, radius), color, material, false)
    newDecorPart(folder, `{prefix}W`, Vector3.new(width, 0.08, span), CFrame.new(-radius, y, 0), color, material, false)
    newDecorPart(folder, `{prefix}E`, Vector3.new(width, 0.08, span), CFrame.new(radius, y, 0), color, material, false)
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
    local slateColor = Color3.fromRGB(58, 55, 70)
    local trimColor = Color3.fromRGB(76, 66, 88)
    local wallColor = Color3.fromRGB(36, 34, 46)
    local accentColor = Color3.fromRGB(255, 110, 72)

    -- Contrasting cobblestone outer floor + inlaid slate inner arena + stone border ring.
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        floorColor,
        Enum.Material.Cobblestone
    )
    local innerSpan = math.max(16, r * 1.35)
    newDecorPart(
        folder,
        "InnerSlateFloor",
        Vector3.new(innerSpan, 0.06, innerSpan),
        CFrame.new(0, topY + 0.03, 0),
        slateColor,
        Enum.Material.Slate,
        false
    )
    addPerimeterRing(folder, "StoneBorder", r - 1.8, topY, 2.4, trimColor, Enum.Material.Slate)

    -- Glowing central spawn rune disc + outer rune ring flush with the floor.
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

    -- Perimeter fortress walls with crenellations/battlements.
    local wallHeight = 14
    local wallThick = 4
    local span = r * 2 + wallThick * 2
    local wallConfigs = {
        { Vector3.new(span, wallHeight, wallThick), Vector3.new(0, topY + wallHeight / 2, -r - wallThick / 2), true },
        { Vector3.new(span, wallHeight, wallThick), Vector3.new(0, topY + wallHeight / 2, r + wallThick / 2), true },
        { Vector3.new(wallThick, wallHeight, r * 2), Vector3.new(-r - wallThick / 2, topY + wallHeight / 2, 0), false },
        { Vector3.new(wallThick, wallHeight, r * 2), Vector3.new(r + wallThick / 2, topY + wallHeight / 2, 0), false },
    }
    for i, cfg in ipairs(wallConfigs) do
        local size = cfg[1] :: Vector3
        local pos = cfg[2] :: Vector3
        local alongX = cfg[3] :: boolean
        newPart(folder, `Wall{i}`, size, pos, wallColor, Enum.Material.Slate)

        local step = 8
        local halfSpan = (r - 6)
        local merlonCount = math.max(1, math.floor((halfSpan * 2) / step))
        for m = 0, merlonCount do
            local offset = -halfSpan + (m / math.max(1, merlonCount)) * (halfSpan * 2)
            local mx = if alongX then offset else pos.X
            local mz = if alongX then pos.Z else offset
            local mSize = if alongX
                then Vector3.new(3.6, 3.2, wallThick + 0.4)
                else Vector3.new(wallThick + 0.4, 3.2, 3.6)
            newPart(
                folder,
                `Merlon{i}_{m}`,
                mSize,
                Vector3.new(mx, topY + wallHeight + 1.6, mz),
                trimColor,
                Enum.Material.Slate
            )
        end
    end

    -- 4 corner towers with collars and glowing beacon caps.
    local cornerDist = r + wallThick / 2
    local corners = {
        { -cornerDist, -cornerDist },
        { cornerDist, -cornerDist },
        { -cornerDist, cornerDist },
        { cornerDist, cornerDist },
    }
    for i, c in ipairs(corners) do
        newPart(
            folder,
            `CornerTower{i}`,
            Vector3.new(9, 22, 9),
            Vector3.new(c[1], topY + 11, c[2]),
            wallColor,
            Enum.Material.Slate
        )
        newPart(
            folder,
            `CornerTowerCollar{i}`,
            Vector3.new(10.2, 1.8, 10.2),
            Vector3.new(c[1], topY + 19, c[2]),
            trimColor,
            Enum.Material.Slate
        )
        local beacon = newPart(
            folder,
            `CornerBeacon{i}`,
            Vector3.new(4, 2.2, 4),
            Vector3.new(c[1], topY + 23.1, c[2]),
            accentColor,
            Enum.Material.Neon
        )
        beacon.CanCollide = false
    end

    -- 8 perimeter braziers with warm fire and point lights.
    local brazierRing = r - 4
    for i = 0, 7 do
        local angle = (i / 8) * math.pi * 2
        local bx = math.cos(angle) * brazierRing
        local bz = math.sin(angle) * brazierRing
        addBrazier(
            folder,
            `Brazier{i}`,
            bx,
            topY,
            bz,
            trimColor,
            accentColor,
            Color3.fromRGB(255, 130, 60),
            Color3.fromRGB(255, 155, 95)
        )
    end

    -- 4 symmetrical articulated cover pillars (wide base + shaft + glowing rune band + capital).
    local pillarOffset = math.max(14, math.floor(r * 0.42))
    local offsets = {
        { pillarOffset, pillarOffset },
        { -pillarOffset, pillarOffset },
        { pillarOffset, -pillarOffset },
        { -pillarOffset, -pillarOffset },
    }
    for i, pos in ipairs(offsets) do
        addArticulatedPillar(
            folder,
            `Pillar{i}`,
            pos[1],
            topY,
            pos[2],
            wallColor,
            trimColor,
            accentColor,
            Enum.Material.Slate
        )
    end

    -- Decorative perimeter props (crates & crystals) clear of the center.
    local propRing = r - 6.5
    local crateColor = Color3.fromRGB(118, 82, 52)
    local crystalColor = Color3.fromRGB(148, 92, 255)
    for i = 0, 3 do
        local angle = (i / 4) * math.pi * 2 + math.pi / 8
        local px = math.cos(angle) * propRing
        local pz = math.sin(angle) * propRing
        newDecorPart(
            folder,
            `Crate{i}A`,
            Vector3.new(3.2, 3.2, 3.2),
            CFrame.new(px, topY + 1.6, pz) * CFrame.Angles(0, angle, 0),
            crateColor,
            Enum.Material.WoodPlanks,
            true
        )
        newDecorPart(
            folder,
            `Crate{i}B`,
            Vector3.new(2.2, 2.2, 2.2),
            CFrame.new(px, topY + 4.3, pz) * CFrame.Angles(0, angle + 0.4, 0),
            crateColor,
            Enum.Material.WoodPlanks,
            true
        )

        local cAngle = angle + math.pi / 4
        local cx = math.cos(cAngle) * propRing
        local cz = math.sin(cAngle) * propRing
        newDecorPart(
            folder,
            `Crystal{i}`,
            Vector3.new(2.0, 5.2, 2.0),
            CFrame.new(cx, topY + 2.4, cz) * CFrame.Angles(0.18, cAngle, -0.15),
            crystalColor,
            Enum.Material.Neon,
            false
        )
    end
end

local function buildCandyArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local pastelGrass = Color3.fromRGB(134, 224, 154)
    local stonePath = Color3.fromRGB(240, 226, 208)
    local fenceWhite = Color3.fromRGB(248, 248, 252)
    local trunkColor = Color3.fromRGB(186, 128, 96)
    local canopyPalette = {
        Color3.fromRGB(255, 148, 198),
        Color3.fromRGB(132, 232, 214),
        Color3.fromRGB(255, 210, 128),
    }

    -- Bright pastel terrain
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        pastelGrass,
        Enum.Material.SmoothPlastic
    )

    -- Stone paths (cross walkways + central plaza circle)
    newDecorPart(
        folder,
        "StonePathX",
        Vector3.new(r * 1.9, 0.08, 9),
        CFrame.new(0, topY + 0.04, 0),
        stonePath,
        Enum.Material.Cobblestone,
        false
    )
    newDecorPart(
        folder,
        "StonePathZ",
        Vector3.new(9, 0.08, r * 1.9),
        CFrame.new(0, topY + 0.04, 0),
        stonePath,
        Enum.Material.Cobblestone,
        false
    )
    local plaza = Instance.new("Part")
    plaza.Name = "CandyPlaza"
    plaza.Shape = Enum.PartType.Cylinder
    plaza.Anchored = true
    plaza.CanCollide = false
    plaza.Size = Vector3.new(0.1, 18, 18)
    plaza.CFrame = CFrame.new(0, topY + 0.05, 0) * CFrame.Angles(0, 0, math.rad(90))
    plaza.Material = Enum.Material.Cobblestone
    plaza.Color = stonePath
    plaza.Parent = folder

    -- White perimeter fences
    local fenceEdge = r - 1.5
    local fenceSpan = fenceEdge * 2
    local rails = {
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 1.8, -fenceEdge) },
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 3.4, -fenceEdge) },
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 1.8, fenceEdge) },
        { Vector3.new(fenceSpan, 0.5, 0.5), Vector3.new(0, topY + 3.4, fenceEdge) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(-fenceEdge, topY + 1.8, 0) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(-fenceEdge, topY + 3.4, 0) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(fenceEdge, topY + 1.8, 0) },
        { Vector3.new(0.5, 0.5, fenceSpan), Vector3.new(fenceEdge, topY + 3.4, 0) },
    }
    for i, rail in ipairs(rails) do
        newPart(folder, `FenceRail{i}`, rail[1], rail[2], fenceWhite, Enum.Material.SmoothPlastic)
    end

    local postCount = math.max(4, math.floor(fenceSpan / 10))
    for i = 0, postCount do
        local offset = -fenceEdge + (i / postCount) * fenceSpan
        newPart(
            folder,
            `FencePostN{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(offset, topY + 2.2, -fenceEdge),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
        newPart(
            folder,
            `FencePostS{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(offset, topY + 2.2, fenceEdge),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
        newPart(
            folder,
            `FencePostW{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(-fenceEdge, topY + 2.2, offset),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
        newPart(
            folder,
            `FencePostE{i}`,
            Vector3.new(0.9, 4.4, 0.9),
            Vector3.new(fenceEdge, topY + 2.2, offset),
            fenceWhite,
            Enum.Material.SmoothPlastic
        )
    end

    -- Stylized round-top trees around the perimeter
    local treeRing = r - 7
    for i = 0, 7 do
        local angle = (i / 8) * math.pi * 2 + math.pi / 8
        local tx = math.cos(angle) * treeRing
        local tz = math.sin(angle) * treeRing
        newPart(
            folder,
            `CandyTrunk{i}`,
            Vector3.new(2.2, 8, 2.2),
            Vector3.new(tx, topY + 4, tz),
            trunkColor,
            Enum.Material.SmoothPlastic
        )
        local top = Instance.new("Part")
        top.Name = `CandyTop{i}`
        top.Shape = Enum.PartType.Ball
        top.Anchored = true
        top.Size = Vector3.new(9, 9, 9)
        top.Position = Vector3.new(tx, topY + 10.5, tz)
        top.Color = canopyPalette[(i % #canopyPalette) + 1]
        top.Material = Enum.Material.SmoothPlastic
        top.TopSurface = Enum.SurfaceType.Smooth
        top.BottomSurface = Enum.SurfaceType.Smooth
        top.Parent = folder
    end
end

local function buildCyberArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local deckColor = Color3.fromRGB(18, 22, 38)
    local frameColor = Color3.fromRGB(32, 40, 62)
    local cyanColor = Color3.fromRGB(0, 225, 255)

    -- Dark tech platform
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        deckColor,
        Enum.Material.SmoothPlastic
    )

    -- Glowing cyan grid trim
    addPerimeterRing(folder, "CyberRim", r - 1.5, topY, 1.2, cyanColor, Enum.Material.Neon)
    local gridStep = math.max(16, math.floor(r / 2.5))
    local gridIndex = 0
    for offset = -gridStep, gridStep, gridStep do
        gridIndex += 1
        newDecorPart(
            folder,
            `GridLineX{gridIndex}`,
            Vector3.new(r * 1.92, 0.06, 0.55),
            CFrame.new(0, topY + 0.03, offset),
            cyanColor,
            Enum.Material.Neon,
            false
        )
        newDecorPart(
            folder,
            `GridLineZ{gridIndex}`,
            Vector3.new(0.55, 0.06, r * 1.92),
            CFrame.new(offset, topY + 0.03, 0),
            cyanColor,
            Enum.Material.Neon,
            false
        )
    end

    -- Translucent holographic perimeter barriers
    local barrierHeight = 12
    local span = r * 2 + 2
    local barriers = {
        { Vector3.new(span, barrierHeight, 0.8), Vector3.new(0, topY + barrierHeight / 2, -r - 0.4) },
        { Vector3.new(span, barrierHeight, 0.8), Vector3.new(0, topY + barrierHeight / 2, r + 0.4) },
        { Vector3.new(0.8, barrierHeight, r * 2), Vector3.new(-r - 0.4, topY + barrierHeight / 2, 0) },
        { Vector3.new(0.8, barrierHeight, r * 2), Vector3.new(r + 0.4, topY + barrierHeight / 2, 0) },
    }
    for i, b in ipairs(barriers) do
        local holo = newPart(folder, `HoloBarrier{i}`, b[1], b[2], cyanColor, Enum.Material.ForceField)
        holo.Transparency = 0.7
    end

    -- 4 symmetrical energy pillars
    local pillarOffset = math.max(14, math.floor(r * 0.42))
    local offsets = {
        { pillarOffset, pillarOffset },
        { -pillarOffset, pillarOffset },
        { pillarOffset, -pillarOffset },
        { -pillarOffset, -pillarOffset },
    }
    for i, pos in ipairs(offsets) do
        addArticulatedPillar(
            folder,
            `EnergyPillar{i}`,
            pos[1],
            topY,
            pos[2],
            deckColor,
            frameColor,
            cyanColor,
            Enum.Material.Metal
        )
        local core = newPart(
            folder,
            `EnergyCore{i}`,
            Vector3.new(2.4, 9.6, 2.4),
            Vector3.new(pos[1], topY + 6.4, pos[2]),
            cyanColor,
            Enum.Material.Neon
        )
        core.CanCollide = false
        local light = Instance.new("PointLight")
        light.Color = cyanColor
        light.Range = 30
        light.Brightness = 1.8
        light.Parent = core
    end
end

local function buildVolcanoArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local basaltColor = Color3.fromRGB(34, 30, 32)
    local obsidianColor = Color3.fromRGB(20, 16, 24)
    local lavaColor = Color3.fromRGB(255, 92, 24)

    -- Dark basalt arena
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        basaltColor,
        Enum.Material.Slate
    )

    -- Glowing lava trim strips
    addPerimeterRing(folder, "LavaRim", r - 2, topY, 2.2, lavaColor, Enum.Material.Neon)
    newDecorPart(
        folder,
        "LavaFissureA",
        Vector3.new(r * 1.4, 0.08, 1.2),
        CFrame.new(0, topY + 0.04, 0) * CFrame.Angles(0, math.rad(45), 0),
        lavaColor,
        Enum.Material.Neon,
        false
    )
    newDecorPart(
        folder,
        "LavaFissureB",
        Vector3.new(r * 1.4, 0.08, 1.2),
        CFrame.new(0, topY + 0.04, 0) * CFrame.Angles(0, math.rad(-45), 0),
        lavaColor,
        Enum.Material.Neon,
        false
    )

    -- 4 obsidian pillars
    local pillarOffset = math.max(14, math.floor(r * 0.42))
    local offsets = {
        { pillarOffset, pillarOffset },
        { -pillarOffset, pillarOffset },
        { pillarOffset, -pillarOffset },
        { -pillarOffset, -pillarOffset },
    }
    for i, pos in ipairs(offsets) do
        addArticulatedPillar(
            folder,
            `ObsidianPillar{i}`,
            pos[1],
            topY,
            pos[2],
            obsidianColor,
            basaltColor,
            lavaColor,
            Enum.Material.Slate
        )
    end

    -- 8 ember braziers
    local brazierRing = r - 4.5
    for i = 0, 7 do
        local angle = (i / 8) * math.pi * 2
        local bx = math.cos(angle) * brazierRing
        local bz = math.sin(angle) * brazierRing
        addBrazier(
            folder,
            `EmberBrazier{i}`,
            bx,
            topY,
            bz,
            obsidianColor,
            lavaColor,
            Color3.fromRGB(255, 95, 20),
            Color3.fromRGB(255, 130, 50)
        )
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

function Worldgen.Start(ctx: any, api: any)
    local assetKit = ctx.get("AssetKit")
    local useProp = type(assetKit) == "table" and type(assetKit.spawn) == "function" and hasModelKey(ctx.Config, "Prop")

    if api.mode ~= "Infinite" then
        if useProp and api.world and type(api.platforms) == "function" then
            spawnPropsForPlatforms(assetKit, api.world, api.platforms())
        end
        return
    end

    if useProp then
        for _, live in pairs(api.chunks) do
            spawnPropsForPlatforms(assetKit, live.folder, live.platforms)
        end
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
                        if useProp then
                            spawnPropsForPlatforms(assetKit, folder, plan.Platforms)
                        end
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
