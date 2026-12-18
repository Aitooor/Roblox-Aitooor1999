--!strict
-- EffectHud: compact pill strip showing active buff/debuff icons, stacks, and duration bars.

local Players = game:GetService("Players")

local EffectPill = require(script.Parent.EffectPill)

local EffectHud = {}

export type PillWidget = EffectPill.Widget

export type Handles = {
    gui: ScreenGui,
    strip: Frame,
    pills: { PillWidget },
}

function EffectHud.build(): Handles
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "StatusEffectsHud", false, true
    local strip = Instance.new("Frame")
    strip.Name = "EffectStrip"
    strip.Position = UDim2.fromOffset(16, 68)
    strip.Size = UDim2.fromOffset(420, 56)
    strip.BackgroundTransparency = 1
    strip.Parent = gui
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = strip
    local player = Players.LocalPlayer
    if player then
        gui.Parent = player:WaitForChild("PlayerGui")
    end
    return { gui = gui, strip = strip, pills = {} }
end

function EffectHud.render(handles: Handles, snapshot: { any }, now: number)
    for _, pill in ipairs(handles.pills) do
        pill.frame:Destroy()
    end
    handles.pills = {}
    for i, entry in ipairs(snapshot) do
        table.insert(handles.pills, EffectPill.create(handles.strip, entry, i, now))
    end
end

function EffectHud.tickBars(handles: Handles, now: number)
    for _, pill in ipairs(handles.pills) do
        local rem = pill.expiresAt - now
        if rem <= 0 then
            pill.frame.Visible = false
        else
            pill.barFill.Size = UDim2.fromScale(math.clamp(rem / pill.duration, 0, 1), 1)
        end
    end
end

return EffectHud
