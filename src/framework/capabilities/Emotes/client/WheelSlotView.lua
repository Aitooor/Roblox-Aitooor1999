--!strict
-- Single circular slot button for the 8-slot radial emote wheel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local WheelSlots = require(ReplicatedStorage.Framework.Capability.Emotes.WheelSlots)
local Visual = require(script.Parent.Parent.Ui.Visual)

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

return function(parent: Instance, index: number, onActivate: () -> ())
    local ox, oy = WheelSlots.radialOffset(index, WheelSlots.MAX_SLOTS, 124)
    local btn = Instance.new("TextButton")
    btn.Name, btn.AnchorPoint, btn.Text, btn.AutoButtonColor = "Slot" .. index, Vector2.new(0.5, 0.5), "", false
    btn.Position, btn.Size = UDim2.new(0.5, ox, 0.5, oy), UDim2.fromOffset(74, 74)
    btn.BackgroundColor3, btn.ZIndex, btn.Parent = rgb(Theme.Background), 12, parent
    Visual.corner(btn, 99)
    Visual.stroke(btn, rgb(Theme.Accent), 2.5)
    Visual.feedback(btn)

    local icon = Instance.new("TextLabel")
    icon.Size, icon.Position, icon.BackgroundTransparency = UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 8), 1
    icon.Font, icon.TextSize, icon.Text, icon.ZIndex = Enum.Font.GothamBlack, 26, "+", 13
    icon.TextColor3, icon.Parent = Color3.new(1, 1, 1), btn

    local title = Instance.new("TextLabel")
    title.Size, title.Position, title.BackgroundTransparency = UDim2.new(1, -10, 0, 18), UDim2.fromOffset(5, 42), 1
    title.Font, title.TextScaled, title.TextColor3 = Enum.Font.GothamBold, true, rgb(Theme.Muted)
    title.Text, title.ZIndex, title.Parent = tostring(index), 13, btn

    btn.Activated:Connect(onActivate)
    return {
        button = btn,
        set = function(row: any, activeId: string?)
            icon.Text = if row then row.Icon else "+"
            title.Text = if row then `{index} {row.Title}` else tostring(index)
            btn.BackgroundColor3 = if row and row.Id == activeId
                then Color3.fromRGB(232, 72, 164)
                elseif row then rgb(row.Accent):Lerp(rgb(Theme.Background), 0.45)
                else rgb(Theme.Background)
        end,
    }
end
