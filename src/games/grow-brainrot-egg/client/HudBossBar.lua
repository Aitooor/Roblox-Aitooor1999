--!strict
-- Compact top Boss HP bar built for HudController.

local NumberFormat = require(script.Parent.NumberFormat)
local UiIcons = require(script.Parent.UiIcons)
local UiTheme = require(script.Parent.UiTheme)

local rgb = Color3.fromRGB

return function(gui: ScreenGui, tr: (string) -> string)
    local boss = Instance.new("Frame")
    boss.Name, boss.Size, boss.AnchorPoint = "BossBar", UDim2.fromOffset(412, 34), Vector2.new(0.5, 0)
    boss.Position, boss.BackgroundColor3, boss.ClipsDescendants = UDim2.new(0.5, 0, 0, 67), UiTheme.BG_DARK, true
    boss.Visible, boss.Parent = false, gui
    UiTheme.corner(boss, 12)
    UiTheme.stroke(boss, rgb(255, 76, 178), 2.5)
    local fill = Instance.new("Frame")
    fill.Size, fill.BackgroundColor3, fill.BorderSizePixel, fill.Parent =
        UDim2.fromScale(0, 1), rgb(246, 62, 168), 0, boss
    UiTheme.corner(fill, 10)
    UiTheme.gloss(fill, rgb(255, 86, 188))
    UiIcons.badge(boss, "boss", UDim2.fromOffset(22, 22), UDim2.fromOffset(6, 6))
    local bt = Instance.new("TextLabel")
    bt.Size, bt.Position, bt.BackgroundTransparency = UDim2.new(1, -36, 1, 0), UDim2.fromOffset(32, 0), 1
    bt.Font, bt.TextSize, bt.TextColor3 = Enum.Font.GothamBlack, 15, UiTheme.TEXT
    bt.TextStrokeTransparency, bt.ZIndex, bt.Text, bt.Parent = 0.25, 3, tr("boss_soon"), boss
    return function(b: any)
        game.Players.LocalPlayer:SetAttribute("BossWait", if b.active then 0 else math.ceil(b.timeLeft or 0))
        gui:SetAttribute("BossActive", b.active == true and (b.maxHp or 0) > 0)
        if b.active and b.maxHp > 0 then
            fill.Size = UDim2.fromScale(math.clamp(b.hp / b.maxHp, 0, 1), 1)
            bt.Text = tr("boss_title")
                .. " P"
                .. tostring(b.phase or 1)
                .. "  "
                .. NumberFormat.compact(b.hp)
                .. "/"
                .. NumberFormat.compact(b.maxHp)
        end
    end
end
