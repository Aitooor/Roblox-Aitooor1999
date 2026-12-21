--!strict
-- Glowing cosmic bridges, welcoming neon archways, and corner light pillars per plot.

local WP = require(script.Parent.WorldPrimitives)
local WorldScenery = require(script.Parent.WorldScenery)

local PlotDecor = {}
local v, rgb, NEON = Vector3.new, Color3.fromRGB, Enum.Material.Neon
local DECK = rgb(30, 22, 68)

local PALETTE: { Color3 } = {
    rgb(82, 232, 255),
    rgb(82, 255, 168),
    rgb(255, 206, 56),
    rgb(255, 96, 198),
    rgb(188, 112, 255),
    rgb(255, 126, 86),
}

local function box(f: Folder, n: string, sz: Vector3, cf: CFrame, c: Color3, m: Enum.Material?, col: boolean): Part
    local p = WP.part(f, n, sz, cf.Position, c, m)
    p.CFrame, p.CanCollide = cf, col
    if not col then
        p.CanTouch, p.CanQuery = false, false
    end
    return p
end

function PlotDecor.decorate(folder: Folder, index: number, origin: Vector3, ang: number)
    local accent = PALETTE[((index - 1) % #PALETTE) + 1]
    local dir = v(math.cos(ang), 0, math.sin(ang))
    local bridgeCf = CFrame.lookAt(dir * 50 + v(0, 0.75, 0), origin)

    box(folder, "BridgeDeck", v(10, 0.7, 20), bridgeCf, DECK, nil, true)
    for _, side in { -4.9, 4.9 } do
        box(folder, "BridgeRail", v(0.45, 0.9, 20), bridgeCf * CFrame.new(side, 0.55, 0), accent, NEON, false)
    end
    for _, z in { -6, 0, 6 } do
        box(folder, "BridgeStep", v(8.2, 0.14, 0.75), bridgeCf * CFrame.new(0, 0.38, z), accent, NEON, false)
    end

    local archCf = CFrame.lookAt(dir * 58.2 + v(0, 1.2, 0), v(0, 1.2, 0))
    for _, side in { -5.4, 5.4 } do
        local colCf = archCf * CFrame.new(side, 5.25, 0)
        box(folder, "ArchColumn", v(1.3, 10.5, 1.3), colCf, DECK, nil, false)
        box(folder, "ArchStrip", v(0.35, 10.5, 1.45), colCf, accent, NEON, false)
    end
    local top = box(folder, "ArchTop", v(12.8, 1.2, 1.5), archCf * CFrame.new(0, 10.7, 0), accent, NEON, false)
    WP.sign(top, "PLOT " .. tostring(index), accent, 2.8)

    local corners = { v(-17, 0, -17), v(17, 0, -17), v(-17, 0, 17), v(17, 0, 17) }
    for idx, off in ipairs(corners) do
        local p = origin + off
        WP.part(folder, "CornerBase", v(1.8, 3.6, 1.8), p + v(0, 2.1, 0), DECK)
        local cap = WP.part(folder, "CornerBeacon", v(1.3, 1.4, 1.3), p + v(0, 4.5, 0), accent, NEON)
        cap.CanCollide, cap.CanTouch, cap.CanQuery = false, false, false
        if idx <= 2 then
            local l = Instance.new("PointLight")
            l.Color, l.Brightness, l.Range = accent, 1.4, 20
            l.Parent = cap
        end
    end
    local rune = box(
        folder,
        "MeteorRune",
        v(0.28, 14.5, 14.5),
        CFrame.new(origin + v(6, 0.55, 0)) * CFrame.Angles(0, 0, math.pi / 2),
        accent,
        NEON,
        false
    )
    rune.Shape, rune.Transparency = Enum.PartType.Cylinder, 0.4
    WorldScenery.addTree(folder, origin + v(-18.5, 0.3, -18.5), accent, 0.82)
    WorldScenery.addTree(folder, origin + v(18.5, 0.3, -18.5), accent, 0.78)
    WorldScenery.addCrystals(folder, origin + v(-18.5, 0.3, 18.5), accent, 0.8)
    WorldScenery.addCrystals(folder, origin + v(18.5, 0.3, 18.5), accent, 0.8)
    for _, side in { -18.2, 18.2 } do
        box(folder, "SideRail", v(0.32, 0.85, 32), CFrame.new(origin + v(side, 1.25, 0)), accent, NEON, false).Transparency =
            0.25
    end
end

return PlotDecor
