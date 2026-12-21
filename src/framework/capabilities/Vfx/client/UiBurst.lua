--!strict
-- UiBurst: lightweight 2D ScreenGui particle emitter for coin pops, confetti, and sparkles.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local UiBurst = {}

local function ensureGui(): ScreenGui?
    local plr = Players.LocalPlayer
    if not plr then
        return nil
    end
    local pg = plr:FindFirstChild("PlayerGui")
    if not pg then
        return nil
    end
    local existing = pg:FindFirstChild("FrameworkUiBurstGui")
    if existing and existing:IsA("ScreenGui") then
        return existing
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "FrameworkUiBurstGui"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 70
    gui.Parent = pg
    return gui
end

function UiBurst.emit(screenPos: UDim2?, color: Color3?, count: number?)
    local gui = ensureGui()
    if not gui then
        return
    end
    local origin = screenPos or UDim2.fromScale(0.5, 0.5)
    local palette = {
        color or Color3.fromHex("#ffd84d"),
        Color3.fromHex("#49d3ff"),
        Color3.fromHex("#ff6fb5"),
        Color3.fromHex("#bc88ff"),
    }
    local total = math.clamp(count or 14, 4, 32)
    for i = 1, total do
        local angle = (i / total) * math.pi * 2 + math.random() * 0.35
        local dist = 65 + math.random(0, 95)
        local p = Instance.new("Frame")
        p.AnchorPoint = Vector2.new(0.5, 0.5)
        p.Position = origin
        p.Size = UDim2.fromOffset(math.random(8, 14), math.random(8, 14))
        p.Rotation = math.random(0, 360)
        p.BackgroundColor3 = palette[((i - 1) % #palette) + 1]
        p.BorderSizePixel = 0
        p.Parent = gui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0.35, 0)
        corner.Parent = p

        local targetPos = UDim2.new(
            origin.X.Scale,
            origin.X.Offset + math.cos(angle) * dist,
            origin.Y.Scale,
            origin.Y.Offset + math.sin(angle) * dist
        )
        local tw = TweenService:Create(p, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = targetPos,
            Rotation = p.Rotation + 180,
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(4, 4),
        })
        tw:Play()
        task.delay(0.6, function()
            p:Destroy()
        end)
    end
end

return UiBurst
