--!strict
local Players = game:GetService("Players")
local WP = require(script.Parent.WorldPrimitives)
local rgb = Color3.fromRGB

local function board(world: Folder, x: number, title: string, tint: Color3)
    local slab = WP.part(world, title, Vector3.new(12, 8, 0.6), Vector3.new(x, 5, -35), rgb(25, 17, 58))
    slab.CFrame = CFrame.lookAt(slab.Position, Vector3.new(0, 5, 14))
    local trim = WP.part(world, "Glow", Vector3.new(12, 0.15, 0.65), slab.Position, tint, Enum.Material.Neon)
    trim.CFrame = slab.CFrame * CFrame.new(0, 4, 0)
    local surface = Instance.new("SurfaceGui")
    surface.Face = Enum.NormalId.Front
    surface.CanvasSize = Vector2.new(600, 400)
    surface.LightInfluence = 0
    surface.Parent = slab
    local function label(y: number, width: number, left: number, color: Color3)
        local text = Instance.new("TextLabel")
        text.Position = UDim2.fromOffset(left, y)
        text.Size = UDim2.fromOffset(width, 54)
        text.Font = Enum.Font.GothamBold
        text.TextColor3 = color
        text.TextScaled = true
        text.BackgroundTransparency = 1
        text.Parent = surface
        return text
    end
    label(14, 550, 25, tint).Text = title
    local slots = {}
    for i = 1, 5 do
        local y = 78 + (i - 1) * 62
        local color = if i == 1 then rgb(255, 215, 83) else rgb(236, 230, 255)
        label(y, 48, 12, tint).Text = tostring(i)
        local name, score = label(y, 300, 75, color), label(y, 190, 385, color)
        name.TextXAlignment = Enum.TextXAlignment.Left
        score.TextXAlignment = Enum.TextXAlignment.Right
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
            pair[1].Text = if player then player.DisplayName else "—"
            pair[2].Text = if player then tostring(player:GetAttribute(key) or 0) else ""
        end
    end
end

return function(world: Folder)
    local coins = board(world, -13, "COINS", rgb(255, 201, 60))
    local rebirths = board(world, 0, "REBIRTHS", rgb(76, 255, 204))
    local hits = board(world, 13, "BOSS DAMAGE", rgb(255, 105, 181))
    while world.Parent do
        coins("PlazaCoins")
        rebirths("PlazaRebirths")
        hits("PlazaDamage")
        task.wait(3)
    end
end
