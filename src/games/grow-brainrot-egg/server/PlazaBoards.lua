--!strict
-- Physical-first plaza leaderboards (4 boards incl. Tiempo Jugado).
-- Binds directly to Workspace.PhysicalMap.Leaderboards.<Name>.Screen when present.

local Workspace = game:GetService("Workspace")
local BoardDisplay = require(script.Parent.BoardDisplay)
local WP = require(script.Parent.WorldPrimitives)
local rgb = Color3.fromRGB

type BoardSpec = {
    name: string,
    attr: string,
    title: string,
    tint: Color3,
    mode: string,
    fallback: Vector3,
}

local BOARDS: { BoardSpec } = {
    { name = "Board_Coins", attr = "PlazaCoins", title = "\u{1FA99} MONEDAS", tint = rgb(255, 206, 56), mode = "number", fallback = Vector3.new(-21, 4, 44) },
    { name = "Board_Rebirths", attr = "PlazaRebirths", title = "\u{1F504} RENACIMIENTOS", tint = rgb(76, 255, 204), mode = "number", fallback = Vector3.new(-7, 4, 48) },
    { name = "Board_Damage", attr = "PlazaDamage", title = "\u{1F4A5} DA\u{00D1}O AL JEFE", tint = rgb(255, 105, 181), mode = "number", fallback = Vector3.new(7, 4, 48) },
    { name = "Board_Playtime", attr = "PlazaPlaytime", title = "\u{23F1}\u{FE0F} TIEMPO JUGADO", tint = rgb(138, 168, 255), mode = "duration", fallback = Vector3.new(21, 4, 44) },
}

local function findPhysicalScreen(name: string): BasePart?
    local phys = Workspace:FindFirstChild("PhysicalMap")
    local folder = phys and phys:FindFirstChild("Leaderboards")
    local model = folder and folder:FindFirstChild(name)
    local screen = model and model:FindFirstChild("Screen")
    return if screen and screen:IsA("BasePart") then screen else nil
end

local function anchorPos(name: string, fallback: Vector3): Vector3
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local mk = anchors and anchors:FindFirstChild(name)
    if mk and mk:IsA("BasePart") then
        return mk.Position
    end
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(Vector3.new(fallback.X, 60, fallback.Z), Vector3.new(0, -120, 0), rp)
    return if hit then hit.Position else fallback
end

local function createFallbackScreen(world: Folder, spec: BoardSpec): BasePart
    local base = anchorPos(spec.name, spec.fallback)
    local cf = CFrame.lookAt(Vector3.new(base.X, base.Y + 6.4, base.Z), Vector3.new(0, base.Y + 6.4, 0))
    local plinth = WP.part(
        world,
        spec.name .. "_Base",
        Vector3.new(12.8, 2.2, 2.6),
        base,
        rgb(210, 214, 228),
        Enum.Material.Marble
    )
    plinth.CFrame = cf * CFrame.new(0, -6.4, 0)
    local frame = WP.part(world, spec.name .. "_Frame", Vector3.new(12.4, 9.2, 1.1), base, rgb(26, 22, 58))
    frame.CFrame = cf
    local trim = WP.part(world, spec.name .. "_Trim", Vector3.new(12.8, 0.35, 1.3), base, spec.tint, Enum.Material.Neon)
    trim.CFrame = cf * CFrame.new(0, 4.7, 0)
    local screen = WP.part(world, spec.name .. "_Screen", Vector3.new(11.4, 8.2, 0.2), base, rgb(16, 18, 42))
    screen.CFrame = cf * CFrame.new(0, 0, -0.58)
    return screen
end

return function(world: Folder)
    local updaters: { { attr: string, fn: (string) -> () } } = {}
    for _, spec in ipairs(BOARDS) do
        local screen = findPhysicalScreen(spec.name) or createFallbackScreen(world, spec)
        table.insert(updaters, { attr = spec.attr, fn = BoardDisplay.attach(screen, spec.title, spec.tint, spec.mode) })
    end
    while world.Parent do
        for _, u in ipairs(updaters) do
            u.fn(u.attr)
        end
        task.wait(3)
    end
end
