--!strict
-- Studio utility: run in Edit mode via execute_luau once Codex finishes.
-- Builds 4 grounded physical 3D Marble & Neon monuments in PhysicalMap.Leaderboards
-- and updates MapAnchors.Board_* so ZERO boards float or block bridges.

local Workspace = game:GetService("Workspace")
local rgb = Color3.fromRGB

local function ensureFolder(parent: Instance, name: string): Folder
    local f = parent:FindFirstChild(name)
    if f and f:IsA("Folder") then
        return f
    end
    local nf = Instance.new("Folder")
    nf.Name, nf.Parent = name, parent
    return nf
end

local phys = ensureFolder(Workspace, "PhysicalMap")
local old = phys:FindFirstChild("Leaderboards")
if old then
    old:Destroy()
end
local folder = ensureFolder(phys, "Leaderboards")
local anchors = ensureFolder(Workspace, "MapAnchors")

local SPECS = {
    { name = "Board_Coins", pos = Vector3.new(27, 60, 43), tint = rgb(255, 206, 56) },
    { name = "Board_Rebirths", pos = Vector3.new(2, 60, 49), tint = rgb(76, 255, 204) },
    { name = "Board_Damage", pos = Vector3.new(-13, 60, 49), tint = rgb(255, 105, 181) },
    { name = "Board_Playtime", pos = Vector3.new(-29, 60, 44), tint = rgb(138, 168, 255) },
}

local function groundY(x: number, z: number): number
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { folder }
    local hit = Workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -160, 0), rp)
    return if hit then hit.Position.Y else 2.5
end

local function mk(parent: Instance, name: string, sz: Vector3, cf: CFrame, col: Color3, mat: Enum.Material): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame, p.Color, p.Material = name, sz, cf, col, mat
    p.Anchored, p.CanCollide = true, true
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

for _, s in ipairs(SPECS) do
    local gy = groundY(s.pos.X, s.pos.Z)
    local basePos = Vector3.new(s.pos.X, gy, s.pos.Z)
    local cf = CFrame.lookAt(basePos + Vector3.new(0, 6.2, 0), Vector3.new(0, gy + 6.2, 0))
    local m = Instance.new("Model")
    m.Name, m.Parent = s.name, folder
    local marble, gold, dark = Enum.Material.Marble, Enum.Material.Metal, Enum.Material.SmoothPlastic

    mk(m, "BaseLower", Vector3.new(13.6, 2.0, 3.4), cf * CFrame.new(0, -6.0, 0), rgb(196, 202, 220), marble)
    mk(m, "BaseUpper", Vector3.new(12.6, 1.0, 2.4), cf * CFrame.new(0, -4.6, 0), rgb(228, 232, 244), marble)
    for _, sx in { -5.9, 5.9 } do
        mk(m, "Pillar", Vector3.new(1.1, 9.4, 1.5), cf * CFrame.new(sx, 0.2, 0), rgb(216, 222, 238), marble)
        mk(m, "Cap", Vector3.new(1.45, 0.5, 1.85), cf * CFrame.new(sx, 5.05, 0), rgb(255, 206, 56), gold)
    end
    mk(m, "Frame", Vector3.new(11.4, 9.0, 1.15), cf * CFrame.new(0, 0.2, 0), rgb(24, 20, 56), dark)
    mk(m, "NeonTrimTop", Vector3.new(11.6, 0.32, 1.3), cf * CFrame.new(0, 4.78, 0), s.tint, Enum.Material.Neon)
    mk(m, "NeonTrimBot", Vector3.new(11.6, 0.28, 1.3), cf * CFrame.new(0, -4.25, 0), s.tint, Enum.Material.Neon)
    mk(m, "Crest", Vector3.new(2.4, 0.9, 0.7), cf * CFrame.new(0, 5.3, 0), rgb(255, 206, 56), gold)
    local screen = mk(m, "Screen", Vector3.new(10.8, 8.2, 0.16), cf * CFrame.new(0, 0.2, -0.62), rgb(16, 18, 42), dark)
    screen.CanCollide, m.PrimaryPart = false, screen

    local mkPart = anchors:FindFirstChild(s.name) :: BasePart?
    if not mkPart then
        mkPart = Instance.new("Part")
        mkPart.Name, mkPart.Size, mkPart.Transparency = s.name, Vector3.new(1, 1, 1), 1
        mkPart.Anchored, mkPart.CanCollide, mkPart.Parent = true, false, anchors
    end
    mkPart.Position = basePos
end

print("Built 4 physical 3D leaderboard monuments in Workspace.PhysicalMap.Leaderboards")
