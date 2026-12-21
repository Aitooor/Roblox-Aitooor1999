--!strict
-- Reusable stylized cosmic trees and neon crystal clusters.

local WorldProps = {}
local v, rgb = Vector3.new, Color3.fromRGB
local NEON, SLATE, GRASS = Enum.Material.Neon, Enum.Material.Slate, Enum.Material.Grass
local TRUNK_COL, ROCK_COL = rgb(98, 62, 86), rgb(46, 36, 78)

WorldProps.GRASS_COL = rgb(68, 178, 146)
WorldProps.ROCK_COL = ROCK_COL
WorldProps.LEAF_PALETTE = {
    rgb(82, 232, 255),
    rgb(255, 118, 212),
    rgb(92, 242, 172),
    rgb(192, 128, 255),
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
    local s, d = scale or 1, WorldProps.deco
    d(parent, "TreeTrunk", v(1.3, 6.2, 1.3) * s, CFrame.new(pos + v(0, 3.1 * s, 0)), TRUNK_COL, Enum.Material.Wood)
    d(parent, "CanopyA", v(5.6, 4.6, 5.6) * s, CFrame.new(pos + v(0, 6.8 * s, 0)), leafColor, GRASS, Enum.PartType.Ball)
    d(
        parent,
        "CanopyB",
        v(4.1, 3.5, 4.1) * s,
        CFrame.new(pos + v(1.7 * s, 7.6 * s, 0.8 * s)),
        leafColor,
        GRASS,
        Enum.PartType.Ball
    )
    local topCol = leafColor:Lerp(Color3.new(1, 1, 1), 0.25)
    d(
        parent,
        "CanopyC",
        v(3.8, 3.2, 3.8) * s,
        CFrame.new(pos + v(-1.1 * s, 8.9 * s, -0.6 * s)),
        topCol,
        GRASS,
        Enum.PartType.Ball
    )
    local lPos = CFrame.new(pos + v(1.4 * s, 4.7 * s, 1.4 * s))
    d(parent, "Lantern", v(0.85, 0.85, 0.85) * s, lPos, rgb(255, 224, 96), NEON, Enum.PartType.Ball)
end

function WorldProps.addCrystals(parent: Instance, pos: Vector3, color: Color3, scale: number?)
    local s, d = scale or 1, WorldProps.deco
    d(
        parent,
        "CrystalBase",
        v(3.2, 1.2, 3.2) * s,
        CFrame.new(pos + v(0, 0.5 * s, 0)),
        ROCK_COL,
        SLATE,
        Enum.PartType.Ball
    )
    for i = 1, 3 do
        local ang = (i - 1) * (math.pi * 2 / 3)
        local h = (3.4 + (i % 2) * 1.1) * s
        local cf = CFrame.new(pos + v(0, 0.8 * s, 0))
            * CFrame.Angles(0, ang, 0)
            * CFrame.new(0, h * 0.4, 0.8 * s)
            * CFrame.Angles(0.32, 0, 0)
        d(parent, "CrystalShard" .. tostring(i), v(0.95 * s, h, 0.95 * s), cf, color, NEON)
    end
end

return WorldProps
