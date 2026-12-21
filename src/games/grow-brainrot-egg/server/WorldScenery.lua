--!strict
-- Scenic cosmic plaza rim dressing and distant floating sky islands with waterfalls.

local WorldProps = require(script.Parent.WorldProps)

local WorldScenery = {}
local v, rgb = Vector3.new, Color3.fromRGB
local NEON, SLATE, GRASS = Enum.Material.Neon, Enum.Material.Slate, Enum.Material.Grass
local deco, PALETTE = WorldProps.deco, WorldProps.LEAF_PALETTE

WorldScenery.addTree = WorldProps.addTree
WorldScenery.addCrystals = WorldProps.addCrystals

function WorldScenery.buildPlazaScenery(root: Folder)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "PlazaScenery", root
    for i = 1, 6 do
        local midAng = ((i - 0.5) / 6) * math.pi * 2
        local col = PALETTE[((i - 1) % #PALETTE) + 1]
        WorldProps.addTree(
            folder,
            v(math.cos(midAng) * 41, 0.8, math.sin(midAng) * 41),
            col,
            if i % 2 == 0 then 1.08 else 0.95
        )
        local ca = midAng + 0.24
        WorldProps.addCrystals(folder, v(math.cos(ca) * 39, 0.7, math.sin(ca) * 39), col, 0.92)
    end
    for i = 1, 4 do
        local a = ((i - 0.5) / 4) * math.pi * 2
        local p = v(math.cos(a) * 13.5, 0.8, math.sin(a) * 13.5)
        deco(folder, "ArenaObelisk", v(1.5, 5.2, 1.5), CFrame.new(p + v(0, 2.6, 0)), WorldProps.ROCK_COL, SLATE)
        deco(
            folder,
            "ObeliskGlow",
            v(0.8, 2.2, 0.8),
            CFrame.new(p + v(0, 6.2, 0)),
            rgb(188, 136, 255),
            NEON,
            Enum.PartType.Ball
        )
    end
end

function WorldScenery.buildSkyIslands(root: Folder)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "SkyIslands", root
    local rot = CFrame.Angles(0, 0, math.pi / 2)
    for i = 1, 6 do
        local ang = ((i - 0.5) / 6) * math.pi * 2
        local dist = if i % 2 == 0 then 152 else 168
        local c = v(math.cos(ang) * dist, 16 + (i % 3) * 8, math.sin(ang) * dist)
        local cap = deco(
            folder,
            "SkyGrass" .. i,
            v(2.2, 26, 26),
            CFrame.new(c) * rot,
            WorldProps.GRASS_COL,
            GRASS,
            Enum.PartType.Cylinder
        )
        cap.CastShadow = false
        deco(
            folder,
            "SkyRockA" .. i,
            v(6.5, 22, 22),
            CFrame.new(c - v(0, 4.2, 0)) * rot,
            WorldProps.ROCK_COL,
            SLATE,
            Enum.PartType.Cylinder
        )
        deco(
            folder,
            "SkyRockB" .. i,
            v(7, 13, 13),
            CFrame.new(c - v(0, 10.5, 0)) * rot,
            WorldProps.ROCK_COL,
            SLATE,
            Enum.PartType.Cylinder
        )
        local col = PALETTE[((i - 1) % #PALETTE) + 1]
        WorldProps.addTree(folder, c + v(3, 1.1, -2), col, 1.15)
        WorldProps.addCrystals(folder, c + v(-4.5, 1.0, 3), col, 1.1)
        local fallCf = CFrame.new(c + v(0, -14, 11.5)) * CFrame.Angles(0, -ang, 0)
        deco(folder, "Waterfall" .. i, v(3.2, 28, 1.1), fallCf, rgb(96, 232, 255), NEON).Transparency = 0.42
    end
end

return WorldScenery
