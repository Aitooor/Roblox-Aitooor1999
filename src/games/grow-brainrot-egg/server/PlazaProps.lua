--!strict
-- Interactive 3D Plaza booths/pedestals and plot Incubator with ProximityPrompts.

local MeshHelper = require(script.Parent.MeshHelper)
local WP = require(script.Parent.WorldPrimitives)

local PlazaProps = {}
local v, rgb, NEON = Vector3.new, Color3.fromRGB, Enum.Material.Neon
local DARK = rgb(32, 22, 68)

local function deco(parent: Instance, name: string, sz: Vector3, pos: Vector3, c: Color3, m: Enum.Material?): Part
    local p = WP.part(parent, name, sz, pos, c, m)
    p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
    return p
end

local function ring(parent: Instance, name: string, h: number, d: number, pos: Vector3, c: Color3)
    local p = deco(parent, name, v(h, d, d), pos, c, NEON)
    p.Shape, p.Orientation = Enum.PartType.Cylinder, v(0, 0, 90)
end

local function addLight(parent: Instance, color: Color3, range: number)
    local l = Instance.new("PointLight")
    l.Color, l.Brightness, l.Range = color, 1.6, range
    l.Parent = parent
end

local function addProp(base: Part, pos: Vector3, c: Color3, kind: string)
    if kind == "egg" then
        if not MeshHelper.clone("BrainrotEgg", base, CFrame.new(pos + v(0, 2.6, 0)), c, 0.85) then
            deco(base, "EggProp", v(2.4, 3.2, 2.4), pos + v(0, 2.3, 0), c, NEON).Shape = Enum.PartType.Ball
        end
    elseif kind == "tool" then
        if
            not MeshHelper.clone(
                "CosmicPickaxe",
                base,
                CFrame.new(pos + v(0, 2.6, 0)) * CFrame.Angles(0, 0, 0.45),
                c,
                1.1
            )
        then
            deco(base, "ToolProp", v(3.2, 0.7, 0.7), pos + v(0, 2.6, 0), c, NEON).Orientation = v(0, 0, 28)
            deco(base, "Handle", v(0.5, 2.6, 0.5), pos + v(0, 1.9, 0), rgb(245, 236, 255))
        end
    elseif kind == "wheel" then
        local d = deco(base, "WheelProp", v(0.5, 3.8, 3.8), pos + v(0, 3, -1.8), c, NEON)
        d.Shape, d.Orientation = Enum.PartType.Cylinder, v(0, 90, 0)
    elseif kind == "rebirth" then
        deco(base, "RebirthOrb", v(2.6, 2.6, 2.6), pos + v(0, 2.5, 0), c, NEON).Shape = Enum.PartType.Ball
        ring(base, "Ring", 0.3, 4.2, pos + v(0, 2.5, 0), rgb(82, 232, 255))
    elseif kind == "fuse" then
        deco(base, "FuseCore", v(2.5, 2.5, 2.5), pos + v(0, 2.6, 0), c, NEON).Shape = Enum.PartType.Ball
        ring(base, "FuseRingA", 0.28, 4.4, pos + v(0, 2.1, 0), rgb(188, 112, 255))
        ring(base, "FuseRingB", 0.28, 3.6, pos + v(0, 3.2, 0), rgb(255, 214, 72))
    end
end

local function station(root: Folder, id: string, title: string, pos: Vector3, c: Color3, tab: string, kind: string)
    local base = WP.part(root, id .. "Stall", v(10, 1.2, 7), pos, DARK)
    deco(base, "Trim", v(10.4, 0.25, 7.4), pos + v(0, 0.62, 0), c, NEON)
    for _, sx in { -4.6, 4.6 } do
        deco(base, "Pillar", v(0.7, 6.4, 0.7), pos + v(sx, 3.6, -3), c, NEON)
    end
    local roof = deco(base, id .. "Roof", v(11, 1.1, 8), pos + v(0, 6.8, 0), c, Enum.Material.SmoothPlastic)
    addLight(roof, c, 20)
    WP.sign(roof, title, c, 3.4)
    local mount = Instance.new("Attachment")
    mount.Position = v(0, 2.6, 0)
    mount.Parent = base
    WP.prompt(mount, "Open", title, tab)
    addProp(base, pos, c, kind)
end

function PlazaProps.buildPlazaStations(root: Folder)
    station(root, "TOOLS", "TOOLS", v(-28, 0.8, -22), rgb(82, 232, 255), "tools", "tool")
    station(root, "EGGS", "EGGS", v(28, 0.8, -22), rgb(82, 255, 168), "eggs", "egg")
    station(root, "WHEEL", "SPIN WHEEL", v(-28, 0.8, 22), rgb(255, 206, 56), "rewards", "wheel")
    station(root, "AVATARS", "AVATARS", v(28, 0.8, 22), rgb(255, 96, 198), "avatars", "none")
    station(root, "REBIRTH", "REBIRTH", v(0, 0.8, 36.5), rgb(188, 112, 255), "rebirth", "rebirth")
    station(root, "FUSE", "FUSE", v(0, 0.8, -36.5), rgb(255, 196, 64), "fuse", "fuse")
end

function PlazaProps.buildIncubator(folder: Folder, pos: Vector3): Part
    local base = WP.part(folder, "Incubator", v(7.4, 1.4, 7.4), pos, DARK)
    ring(base, "NeonRing", 0.35, 8.2, pos + v(0, 0.72, 0), rgb(188, 136, 255))
    ring(base, "TopRing", 0.25, 5.4, pos + v(0, 4.5, 0), rgb(82, 232, 255))
    local dome = deco(base, "GlassDome", v(6.2, 6.2, 6.2), pos + v(0, 3.1, 0), rgb(170, 220, 255), Enum.Material.Glass)
    dome.Shape, dome.Transparency = Enum.PartType.Ball, 0.65
    if not MeshHelper.clone("BrainrotEgg", base, CFrame.new(pos + v(0, 2.8, 0)), rgb(82, 255, 168), 0.75) then
        local core = deco(base, "EggCore", v(2.2, 2.9, 2.2), pos + v(0, 2.8, 0), rgb(82, 255, 168), NEON)
        core.Shape = Enum.PartType.Ball
    end
    addLight(base, rgb(188, 136, 255), 18)
    WP.sign(base, "INCUBATOR", rgb(255, 255, 255), 6.2)
    WP.prompt(base, "Hatch Eggs", "Incubator", "eggs")
    return base
end

return PlazaProps
