--!strict
-- Sunny island perimeter dressing, stepping-stone plaza paths, and organic sky islands.

local WorldProps = require(script.Parent.WorldProps)

local WorldScenery = {}
local v, rgb = Vector3.new, Color3.fromRGB
local SLATE, GRASS = Enum.Material.Slate, Enum.Material.Grass
local deco, PALETTE = WorldProps.deco, WorldProps.LEAF_PALETTE

WorldScenery.addTree = WorldProps.addTree
WorldScenery.addCrystals = WorldProps.addCrystals

local function addSteppingPath(folder: Folder, from: Vector3, to: Vector3, steps: number)
    local stone = rgb(216, 206, 184)
    for i = 0, steps do
        local p = from:Lerp(to, i / steps)
        local slab = deco(
            folder,
            "StepStone",
            v(0.28, 3.2, 3.2),
            CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2),
            stone,
            SLATE,
            Enum.PartType.Cylinder
        )
        slab.CastShadow = false
    end
end

function WorldScenery.buildPlazaScenery(root: Folder)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "PlazaScenery", root
    addSteppingPath(folder, v(0, 1.92, 22), v(0, 1.92, 9), 4)
    addSteppingPath(folder, v(0, 1.92, 20), v(13, 1.92, 12), 4)
    addSteppingPath(folder, v(0, 1.92, 20), v(-13, 1.92, 10), 4)
    for i = 1, 10 do
        local ang = ((i - 0.5) / 10) * math.pi * 2
        local dist = if i % 2 == 0 then 44 else 48
        local col = PALETTE[((i - 1) % #PALETTE) + 1]
        WorldProps.addTree(
            folder,
            v(math.cos(ang) * dist, 1.8, math.sin(ang) * dist),
            col,
            if i % 2 == 0 then 1.1 else 0.95
        )
        if i % 2 == 1 then
            local ca = ang + 0.16
            WorldProps.addCrystals(folder, v(math.cos(ca) * 39, 1.8, math.sin(ca) * 39), col, 0.85)
        end
    end
end

function WorldScenery.buildSkyIslands(root: Folder)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "SkyIslands", root
    for i = 1, 6 do
        local ang = ((i - 0.5) / 6) * math.pi * 2
        local dist = if i % 2 == 0 then 185 else 210
        local c = v(math.cos(ang) * dist, 28 + (i % 3) * 7, math.sin(ang) * dist)
        local rock = deco(
            folder,
            "SkyRock" .. i,
            v(28, 16, 26),
            CFrame.new(c - v(0, 5.5, 0)),
            rgb(132, 126, 122),
            SLATE,
            Enum.PartType.Ball
        )
        rock.CastShadow = false
        local under = deco(
            folder,
            "SkyRockTip" .. i,
            v(14, 14, 14),
            CFrame.new(c - v(0, 12.5, 0)),
            rgb(110, 106, 104),
            SLATE,
            Enum.PartType.Ball
        )
        under.CastShadow = false
        local cap = deco(
            folder,
            "SkyGrass" .. i,
            v(30, 5.5, 28),
            CFrame.new(c + v(0, 0.6, 0)),
            rgb(88, 192, 96),
            GRASS,
            Enum.PartType.Ball
        )
        cap.CastShadow = false
        local col = PALETTE[((i - 1) % #PALETTE) + 1]
        WorldProps.addTree(folder, c + v(3, 2.2, -2), col, 1.1)
        local fallCf = CFrame.new(c + v(0, -14, 11.5)) * CFrame.Angles(0, -ang, 0)
        local water = deco(folder, "Waterfall" .. i, v(2.4, 24, 0.8), fallCf, rgb(112, 214, 250), Enum.Material.Glass)
        water.Transparency = 0.45
    end
end

return WorldScenery
