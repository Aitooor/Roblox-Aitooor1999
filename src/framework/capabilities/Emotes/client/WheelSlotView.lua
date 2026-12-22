--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WheelSlots = require(ReplicatedStorage.Framework.Capability.Emotes.WheelSlots)
local Visual = require(script.Parent.Parent.Ui.Visual)
local Look = require(script.Parent.WheelLook)

return function(parent: Instance, index: number, onActivate: () -> (), onHover: () -> ())
    local ox, oy = WheelSlots.radialOffset(index, WheelSlots.MAX_SLOTS, 125)
    local btn = Instance.new("TextButton")
    btn.Name, btn.AnchorPoint, btn.Text, btn.AutoButtonColor = "Slot" .. index, Vector2.new(0.5, 0.5), "", false
    btn.Position, btn.Size = UDim2.new(0.5, ox, 0.5, oy), UDim2.fromOffset(86, 74)
    btn.BackgroundColor3, btn.ZIndex, btn.Parent = Color3.new(1, 1, 1), 15, parent
    local rim, fill = Look.plate(btn, 19, Look.cyan, 2)
    Visual.feedback(btn)
    Look.focus(btn)

    local shortcut = Look.text(btn, tostring(index), 11, UDim2.fromOffset(7, 6), UDim2.fromOffset(19, 17), 17)
    shortcut.BackgroundColor3, shortcut.BackgroundTransparency = Look.ink, 0.15
    Visual.corner(shortcut, 5)
    local icon = Look.text(btn, "", 28, UDim2.fromOffset(0, 4), UDim2.new(1, 0, 0, 41), 16)
    local title = Look.text(btn, "", 11, UDim2.fromOffset(4, 45), UDim2.new(1, -8, 0, 21), 16)
    local playingDot = Instance.new("Frame")
    playingDot.Position, playingDot.Size = UDim2.new(1, -16, 0, 9), UDim2.fromOffset(8, 8)
    playingDot.BackgroundColor3, playingDot.ZIndex, playingDot.Parent = Look.yellow, 17, btn
    Visual.corner(playingDot, 9)

    btn.Activated:Connect(onActivate)
    btn.MouseEnter:Connect(onHover)
    return {
        button = btn,
        set = function(row: any, playing: boolean, selected: boolean)
            local hue = if row then Look.tint(row.Accent) else Look.violet
            icon.Text, title.Text = if row then row.Icon else "+", if row then row.Title else "Equipar"
            icon.TextColor3 = if row or selected then Look.white else Look.muted
            title.TextColor3 = if selected or row then Look.white else Look.muted
            Look.color(fill, Look.night:Lerp(hue, if selected then 0.56 elseif row then 0.31 else 0.12), Look.ink)
            rim.Color, rim.Thickness = if selected then Look.yellow else hue, if selected then 3.5 else 2
            rim.Transparency = if row or selected then 0.08 else 0.45
            shortcut.TextColor3 = if selected then Look.yellow else Look.muted
            playingDot.Visible = playing
        end,
    }
end
