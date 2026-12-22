--!strict
-- Physical-first plaza leaderboards (4 boards incl. Tiempo Jugado).
-- Binds directly to Workspace.PhysicalMap.Leaderboards.<Name>.Screen when present.

local Workspace = game:GetService("Workspace")
local BoardDisplay = require(script.Parent.BoardDisplay)
local createFallbackScreen = require(script.Parent.BoardFallback)
local rgb = Color3.fromRGB

type BoardSpec = {
    name: string,
    attr: string,
    title: string,
    tint: Color3,
    mode: string,
    localeKey: string,
    fallback: Vector3,
}

local BOARDS: { BoardSpec } = {
    {
        name = "Board_Coins",
        attr = "PlazaCoins",
        title = "\u{1FA99} MONEDAS",
        tint = rgb(255, 206, 56),
        mode = "number",
        localeKey = "board_coins",
        fallback = Vector3.new(27, 2.2, 43),
    },
    {
        name = "Board_Rebirths",
        attr = "PlazaRebirths",
        title = "\u{1F504} RENACIMIENTOS",
        tint = rgb(76, 255, 204),
        mode = "number",
        localeKey = "board_rebirths",
        fallback = Vector3.new(2, 2.2, 49),
    },
    {
        name = "Board_Damage",
        attr = "PlazaDamage",
        title = "\u{1F4A5} DA\u{00D1}O AL JEFE",
        tint = rgb(255, 105, 181),
        mode = "number",
        localeKey = "board_damage",
        fallback = Vector3.new(-13, 2.2, 49),
    },
    {
        name = "Board_Playtime",
        attr = "PlazaPlaytime",
        title = "\u{23F1}\u{FE0F} TIEMPO JUGADO",
        tint = rgb(138, 168, 255),
        mode = "duration",
        localeKey = "board_playtime",
        fallback = Vector3.new(-29, 2.2, 44),
    },
}

local function findPhysicalScreen(name: string): BasePart?
    local phys = Workspace:FindFirstChild("PhysicalMap")
    local folder = phys and phys:FindFirstChild("Leaderboards")
    local model = folder and folder:FindFirstChild(name)
    local screen = model and model:FindFirstChild("Screen")
    return if screen and screen:IsA("BasePart") then screen else nil
end

return function(world: Folder)
    local updaters: { { attr: string, fn: (string) -> () } } = {}
    for _, spec in ipairs(BOARDS) do
        local screen = findPhysicalScreen(spec.name) or createFallbackScreen(world, spec)
        table.insert(
            updaters,
            { attr = spec.attr, fn = BoardDisplay.attach(screen, spec.title, spec.tint, spec.mode, spec.localeKey) }
        )
    end
    while world.Parent do
        for _, u in ipairs(updaters) do
            u.fn(u.attr)
        end
        task.wait(3)
    end
end
