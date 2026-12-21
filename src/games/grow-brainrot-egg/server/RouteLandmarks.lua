--!strict
-- Geometry follows the existing bridge centreline and stays clear of the playable lane.
local anchors = require(script.Parent.AnchorUtil)
local v, cf, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local stone, ice, leaf, sun = rgb(49, 38, 100), rgb(75, 232, 255), rgb(109, 234, 119), rgb(255, 209, 71)

return function(root: Folder)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "RouteLandmarks", root
    local function part(name: string, size: Vector3, pose: CFrame, color: Color3, glow: boolean?): Part
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
        p.Name, p.Size, p.CFrame, p.Color = name, size, pose, color
        p.Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
        p.Parent = folder
        return p
    end
    local meadow = anchors.pos("MeadowCenter", v(0, 2.2, -118))
    for _, side in { -1, 1 } do
        for i = 0, 3 do
            local base = cf(meadow + v(side * (9 + i * 2), 0, 17 - i * 10))
            local height = 4 + i % 2 * 2
            part("Stem", v(0.55, height, 0.55), base * cf(0, height / 2, 0), leaf)
            for k = 1, 5 do
                local angle = math.pi * 2 * k / 5
                local petal = base * cf(0, height, 0) * CFrame.Angles(0, side * 0.4, angle) * cf(0, 1.14, 0)
                part("Petal", v(1.55, 2, 0.7), petal, if i % 2 == 0 then sun else rgb(255, 126, 185)).Shape =
                    Enum.PartType.Ball
            end
            part("Pollen", v(1.7, 1.7, 1.25), base * cf(0, height, 0.4), rgb(255, 244, 181), true).Shape =
                Enum.PartType.Ball
        end
        for i = 1, 5 do
            part("Guide", v(0.36, 0.1, 3), cf(side * 4, 2.63, -51 - i * 7), sun, true)
        end
    end
    local canyon = anchors.pos("CrystalCenter", v(0, 2.2, -218))
    for i = -1, 1 do
        local base = cf(canyon + v(0, 0, i * 27))
        for _, side in { -1, 1 } do
            local x = side * 12
            local pillar = base * cf(x, 5, 0) * CFrame.Angles(0, 0.35, -side * 0.1)
            part("Basalt", v(4, 11, 4), pillar, stone)
            part("Seam", v(0.65, 10, 4.1), pillar, ice, true)
            local crown = base * cf(side * 6.8, 12, 0) * CFrame.Angles(0, 0, -side * 0.42)
            part("Arch", v(15, 2.7, 3.8), crown, rgb(99, 78, 190))
            part("Frost", v(14, 0.45, 4), crown, ice, true)
        end
        part("Keystone", v(2.7, 2.7, 2.7), base * cf(0, 14.4, 0) * CFrame.Angles(0, 0.75, 0.78), ice, true)
    end
    local center = anchors.pos("BossCenter", v(0, 2.4, -320))
    for i = 1, 12 do
        local angle = i * math.pi / 6
        local pose = cf(center) * CFrame.Angles(0, angle, 0) * cf(0, 0.18, 18)
        part("SafeRim", v(8.7, 0.24, 0.68), pose, sun, true)
        if i % 6 ~= 0 then
            local tooth = pose * cf(0, 3, 12) * CFrame.Angles(-0.28, 0, 0.15)
            part("Obsidian", v(4, 9, 4), tooth, stone)
            part("Lava", v(4.1, 0.65, 4.1), tooth, rgb(255, 78, 62), true)
        end
    end
end
