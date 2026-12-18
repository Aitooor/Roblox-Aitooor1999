--!strict
-- ComboHudView: constructs the Combo ScreenGui, badge, progress bar, and Fever banner.

local Players = game:GetService("Players")

local ComboHudView = {}

export type Handles = {
    gui: ScreenGui,
    badge: Frame,
    scale: UIScale,
    countLabel: TextLabel,
    tierLabel: TextLabel,
    barFill: Frame,
    stroke: UIStroke,
    feverBanner: Frame,
    feverTween: Tween?,
    punchTween: Tween?,
}

local function box(parent: Instance, size: UDim2, pos: UDim2, color: Color3, r: number): Frame
    local f = Instance.new("Frame")
    f.Size, f.Position, f.BackgroundColor3, f.BorderSizePixel, f.Parent = size, pos, color, 0, parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = f
    return f
end

local function text(parent: Instance, size: UDim2, pos: UDim2, px: number, right: boolean): TextLabel
    local l = Instance.new("TextLabel")
    l.Size, l.Position, l.BackgroundTransparency = size, pos, 1
    l.Font, l.TextSize, l.TextColor3, l.Parent = Enum.Font.GothamBlack, px, Color3.new(1, 1, 1), parent
    l.TextXAlignment = if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center
    return l
end

function ComboHudView.build(): Handles
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "ComboHud", false, true

    local base = Color3.fromRGB(235, 240, 255)
    local badge = box(gui, UDim2.fromOffset(210, 86), UDim2.new(1, -28, 0.42, 0), Color3.fromRGB(18, 20, 30), 12)
    badge.Name, badge.AnchorPoint, badge.BackgroundTransparency, badge.Visible =
        "ComboBadge", Vector2.new(1, 0.5), 0.12, false

    local scale = Instance.new("UIScale")
    scale.Parent = badge

    local stroke = Instance.new("UIStroke")
    stroke.Thickness, stroke.Color, stroke.Parent = 2, base, badge

    local countLabel = text(badge, UDim2.new(1, -16, 0, 36), UDim2.fromOffset(8, 6), 30, true)
    local tierLabel = text(badge, UDim2.new(1, -16, 0, 22), UDim2.fromOffset(8, 42), 15, true)
    local barBg = box(badge, UDim2.new(1, -16, 0, 8), UDim2.new(0, 8, 1, -14), Color3.fromRGB(40, 44, 62), 4)
    local barFill = box(barBg, UDim2.fromScale(1, 1), UDim2.new(), base, 4)

    local feverBanner = box(gui, UDim2.fromOffset(280, 40), UDim2.new(0.5, 0, 0, 18), Color3.fromRGB(255, 185, 25), 10)
    feverBanner.Name, feverBanner.AnchorPoint, feverBanner.Visible = "FeverBanner", Vector2.new(0.5, 0), false

    local feverText = text(feverBanner, UDim2.fromScale(1, 1), UDim2.new(), 20, false)
    feverText.Text, feverText.TextColor3 = "FEVER MODE! x5.0", Color3.fromRGB(30, 18, 0)

    local player = Players.LocalPlayer
    if player then
        gui.Parent = player:WaitForChild("PlayerGui")
    end

    return {
        gui = gui,
        badge = badge,
        scale = scale,
        countLabel = countLabel,
        tierLabel = tierLabel,
        barFill = barFill,
        stroke = stroke,
        feverBanner = feverBanner,
        feverTween = nil,
        punchTween = nil,
    }
end

return ComboHudView
