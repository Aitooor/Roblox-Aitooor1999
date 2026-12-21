--!strict
-- Sunny island perimeter dressing (real trees, natural crystals) and gentle sky islands.

local WorldProps = require(script.Parent.WorldProps)

local WorldScenery = {}
local v, rgb = Vector3.new, Color3.fromRGB
local SLATE, GRASS = Enum.Material.Slate, Enum.Material.Grass
local deco, PALETTE = WorldProps.deco, WorldProps.LEAF_PALETTE

WorldScenery.addTree = WorldProps.addTree
WorldScenery.addCrystals = WorldProps.addCrystals

function WorldScenery.buildPlazaScenery(root: Folder)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "PlazaScenery", root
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
    local rot = CFrame.Angles(0, 0, math.pi / 2)
    for i = 1, 6 do
        local ang = ((i - 0.5) / 6) * math.pi * 2
        local dist = if i % 2 == 0 then 156 else 174
        local c = v(math.cos(ang) * dist, 18 + (i % 3) * 8, math.sin(ang) * dist)
        local cap = deco(
            folder,
            "SkyGrass" .. i,
            v(2.4, 28, 28),
            CFrame.new(c) * rot,
            rgb(84, 188, 92),
            GRASS,
            Enum.PartType.Cylinder
        )
        cap.CastShadow = false
        deco(
            folder,
            "SkyRockA" .. i,
            v(7.0, 23, 23),
            CFrame.new(c - v(0, 4.4, 0)) * rot,
            rgb(138, 134, 128),
            SLATE,
            Enum.PartType.Cylinder
        )
        local col = PALETTE[((i - 1) % #PALETTE) + 1]
        WorldProps.addTree(folder, c + v(3, 1.2, -2), col, 1.15)
        local fallCf = CFrame.new(c + v(0, -14, 12.5)) * CFrame.Angles(0, -ang, 0)
        local water = deco(folder, "Waterfall" .. i, v(2.8, 26, 0.9), fallCf, rgb(120, 212, 248), Enum.Material.Glass)
        water.Transparency = 0.45
    end
end

return WorldScenery
