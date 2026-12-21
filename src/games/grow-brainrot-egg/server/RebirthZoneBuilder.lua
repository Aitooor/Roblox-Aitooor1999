--!strict
-- Builds the 3 Rebirth-gated floating progression islands with laser gates and high-value meteors.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RebirthZones = require(ReplicatedStorage.Games.GrowBrainrotEgg.RebirthZones)
local MeshHelper = require(script.Parent.MeshHelper)
local WP = require(script.Parent.WorldPrimitives)
local WorldProps = require(script.Parent.WorldProps)

local RebirthZoneBuilder = {}
local v, rgb, NEON = Vector3.new, Color3.fromRGB, Enum.Material.Neon

local function buildGate(folder: Folder, dir: Vector3, origin: Vector3, title: string, accent: Color3)
    local gateCf = CFrame.lookAt(dir * 92 + v(0, 1.0, 0), origin)
    for _, side in { -4.6, 4.6 } do
        local p = WP.part(folder, "GatePillar", v(1.2, 9.5, 1.2), origin, rgb(52, 46, 86))
        p.CFrame = gateCf * CFrame.new(side, 4.75, 0)
    end
    local bar = WP.part(folder, "GateTop", v(10.6, 1.2, 1.4), origin, accent, NEON)
    bar.CFrame = gateCf * CFrame.new(0, 9.6, 0)
    bar.CanCollide = false
    WP.sign(bar, title, accent, 2.8)
    local wall = WP.part(folder, "GateBarrier", v(8.2, 8.2, 0.35), origin, accent, NEON)
    wall.CFrame = gateCf * CFrame.new(0, 4.5, 0)
    wall.Transparency, wall.CanCollide, wall.CanTouch, wall.CanQuery = 0.72, false, false, false
end

function RebirthZoneBuilder.build(root: Folder)
    local host = Instance.new("Folder")
    host.Name, host.Parent = "RebirthZones", root
    for _, z in ipairs(RebirthZones.list()) do
        local ang = math.rad(z.angleDeg)
        local dir = v(math.cos(ang), 0, math.sin(ang))
        local origin = dir * 112 + v(0, 2.2, 0)
        local accent = rgb(z.color[1], z.color[2], z.color[3])
        local folder = Instance.new("Folder")
        folder.Name, folder.Parent = "Zone_" .. z.id, host

        local bridge = WP.part(folder, "Bridge", v(8.6, 0.8, 34), origin, rgb(206, 198, 228), Enum.Material.Cobblestone)
        bridge.CFrame = CFrame.lookAt(dir * 82 + v(0, 1.2, 0), origin)
        for _, side in { -4.4, 4.4 } do
            local rail = WP.part(folder, "BridgeGlow", v(0.4, 0.8, 34), origin, accent, NEON)
            rail.CFrame = bridge.CFrame * CFrame.new(side, 0.45, 0)
            rail.CanCollide, rail.CanTouch, rail.CanQuery = false, false, false
        end

        buildGate(folder, dir, origin, `{z.title} • x{z.mult}`, accent)
        WP.part(folder, "GrassCap", v(34, 1.2, 34), origin, rgb(78, 198, 118), Enum.Material.Grass)
        WP.part(
            folder,
            "StonePad",
            v(26, 1.35, 26),
            origin + v(0, 0.1, 0),
            rgb(204, 196, 224),
            Enum.Material.Cobblestone
        )
        WP.part(folder, "Cliff", v(24, 9, 24), origin - v(0, 4.8, 0), rgb(118, 108, 148), Enum.Material.Slate)

        WorldProps.addTree(folder, origin + v(-12, 0.6, -12), accent, 1.05)
        WorldProps.addCrystals(folder, origin + v(12, 0.6, -12), accent, 1.15)
        WorldProps.addCrystals(folder, origin + v(-12, 0.6, 12), accent, 1.1)

        local coreCf = CFrame.new(origin + v(0, 3.8, 0))
        if not MeshHelper.clone("MeteorRock", folder, coreCf, accent, 1.45) then
            local orb = WP.part(folder, "ZoneCore", v(5.5, 5.5, 5.5), origin + v(0, 3.8, 0), accent, NEON)
            orb.Shape = Enum.PartType.Ball
        end
    end
end

return RebirthZoneBuilder
