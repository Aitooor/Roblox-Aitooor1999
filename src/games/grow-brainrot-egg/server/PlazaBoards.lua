--!strict
-- Leaderboards anchored at MapAnchors.Board_* facing the plaza.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local WP = require(script.Parent.WorldPrimitives)
local rgb = Color3.fromRGB

local function anchorPos(name: string, fallback: Vector3): Vector3
    local anchors = Workspace:FindFirstChild("MapAnchors")
    local mk = if anchors then anchors:FindFirstChild(name) else nil
    if mk and mk:IsA("BasePart") then
        return mk.Position
    end
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Workspace.Terrain }
    local hit = Workspace:Raycast(Vector3.new(fallback.X, 60, fallback.Z), Vector3.new(0, -120, 0), rp)
    return if hit then hit.Position else fallback
end

local function board(world: Folder, anchorName: string, fx: number, title: string, tint: Color3)
    local base = anchorPos(anchorName, Vector3.new(fx, 6, 56))
    local slab = WP.part(world, title, Vector3.new(12, 8, 0.7), base + Vector3.new(0, 6.2, 0), rgb(25, 17, 58))
    slab.CFrame = CFrame.lookAt(slab.Position, Vector3.new(0, slab.Position.Y, 0))
    for _, sx in { -4.6, 4.6 } do
        local post =
            WP.part(world, "BoardPost", Vector3.new(0.8, 3.4, 0.8), slab.Position, rgb(112, 74, 46), Enum.Material.Wood)
        post.CFrame = slab.CFrame * CFrame.new(sx, -5.2, 0)
    end
    local trim = WP.part(world, "Glow", Vector3.new(12.2, 0.25, 0.8), slab.Position, tint, Enum.Material.Neon)
    trim.CFrame = slab.CFrame * CFrame.new(0, 4.05, 0)
    local surface = Instance.new("SurfaceGui")
    surface.Face, surface.CanvasSize, surface.LightInfluence, surface.Parent =
        Enum.NormalId.Front, Vector2.new(600, 400), 0, slab
    local function label(y: number, width: number, left: number, color: Color3)
        local text = Instance.new("TextLabel")
        text.Position, text.Size = UDim2.fromOffset(left, y), UDim2.fromOffset(width, 54)
        text.Font, text.TextColor3, text.TextScaled, text.BackgroundTransparency, text.Parent =
            Enum.Font.GothamBlack, color, true, 1, surface
        return text
    end
    label(14, 550, 25, tint).Text = title
    local slots = {}
    for i = 1, 5 do
        local y = 78 + (i - 1) * 62
        local color = if i == 1 then rgb(255, 215, 83) else rgb(236, 230, 255)
        label(y, 48, 12, tint).Text = tostring(i)
        local name, score = label(y, 300, 75, color), label(y, 190, 385, color)
        name.TextXAlignment, score.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
        slots[i] = { name, score }
    end
    return function(key: string)
        local rows = Players:GetPlayers()
        table.sort(rows, function(a, b)
            local va, vb = a:GetAttribute(key) or 0, b:GetAttribute(key) or 0
            return if va == vb then a.UserId < b.UserId else va > vb
        end)
        for i, pair in slots do
            local player = rows[i]
            pair[1].Text = if player then player.DisplayName else "-"
            pair[2].Text = if player then tostring(player:GetAttribute(key) or 0) else ""
        end
    end
end

return function(world: Folder)
    local coins = board(world, "Board_Coins", -13.5, "MONEDAS", rgb(255, 201, 60))
    local rebirths = board(world, "Board_Rebirths", 0, "RENACIMIENTOS", rgb(76, 255, 204))
    local hits = board(world, "Board_Damage", 13.5, "DA\u{00D1}O AL JEFE", rgb(255, 105, 181))
    while world.Parent do
        coins("PlazaCoins")
        rebirths("PlazaRebirths")
        hits("PlazaDamage")
        task.wait(3)
    end
end
