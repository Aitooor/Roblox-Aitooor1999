--!strict
-- Reusable stylized cosmic trees and crystal clusters (uses GameMeshes PBR when available).

local MeshHelper = require(script.Parent.MeshHelper)

local WorldProps = {}
local v, rgb = Vector3.new, Color3.fromRGB
local NEON, SLATE, GRASS = Enum.Material.Neon, Enum.Material.Slate, Enum.Material.Grass
local TRUNK_COL, ROCK_COL = rgb(124, 84, 62), rgb(118, 108, 148)

WorldProps.GRASS_COL = rgb(78, 198, 118)
WorldProps.ROCK_COL = ROCK_COL
WorldProps.LEAF_PALETTE = {
    rgb(86, 218, 168),
    rgb(255, 134, 212),
    rgb(92, 228, 255),
    rgb(192, 136, 255),
}

function WorldProps.deco(
    parent: Instance,
    name: string,
    sz: Vector3,
    cf: CFrame,
    c: Color3,
    mat: Enum.Material?,
    shape: Enum.PartType?
): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame, p.Anchored = name, sz, cf, true
    p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
    p.Color, p.Material = c, mat or Enum.Material.SmoothPlastic
    p.Shape = shape or Enum.PartType.Block
    p.Parent = parent
    return p
end

function WorldProps.addTree(parent: Instance, pos: Vector3, leafColor: Color3, scale: number?)
    local s = scale or 1
    if MeshHelper.clone("CosmicTree", parent, CFrame.new(pos + v(0, 4.8 * s, 0)), nil, s) then
        return
    end
    local d = WorldProps.deco
    d(parent, "TreeTrunk", v(1.3, 6.2, 1.3) * s, CFrame.new(pos + v(0, 3.1 * s, 0)), TRUNK_COL, Enum.Material.Wood)
    d(parent, "CanopyA", v(5.6, 4.6, 5.6) * s, CFrame.new(pos + v(0, 6.8 * s, 0)), leafColor, GRASS, Enum.PartType.Ball)
    local bCf = CFrame.new(pos + v(1.7 * s, 7.6 * s, 0.8 * s))
    d(parent, "CanopyB", v(4.1, 3.5, 4.1) * s, bCf, leafColor, GRASS, Enum.PartType.Ball)
    local cCf = CFrame.new(pos + v(-1.1 * s, 8.9 * s, -0.6 * s))
    d(
        parent,
        "CanopyC",
        v(3.8, 3.2, 3.8) * s,
        cCf,
        leafColor:Lerp(Color3.new(1, 1, 1), 0.25),
        GRASS,
        Enum.PartType.Ball
    )
end

function WorldProps.addCrystals(parent: Instance, pos: Vector3, color: Color3, scale: number?)
    local s = scale or 1
    if MeshHelper.clone("CrystalCluster", parent, CFrame.new(pos + v(0, 2.2 * s, 0)), color, s) then
        return
    end
    local d = WorldProps.deco
    local baseCf = CFrame.new(pos + v(0, 0.5 * s, 0))
    d(parent, "CrystalBase", v(3.2, 1.2, 3.2) * s, baseCf, ROCK_COL, SLATE, Enum.PartType.Ball)
    for i = 1, 3 do
        local ang = (i - 1) * (math.pi * 2 / 3)
        local h = (3.4 + (i % 2) * 1.1) * s
        local cf = CFrame.new(pos + v(0, 0.8 * s, 0)) * CFrame.Angles(0, ang, 0) * CFrame.new(0, h * 0.4, 0.8 * s)
        d(parent, "CrystalShard" .. tostring(i), v(0.95 * s, h, 0.95 * s), cf * CFrame.Angles(0.32, 0, 0), color, NEON)
    end
end

return WorldProps
