--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Layout = require(ReplicatedStorage.Framework.Capability.Ui.Layout)

return function(gui: ScreenGui)
    local scale = Instance.new("UIScale")
    scale.Parent = gui
    local function update()
        local size = gui.AbsoluteSize
        scale.Scale = Layout.scale(size.X, math.max(1, size.Y - 24))
        local compact = size.Y < 550 or size.X < 760
        gui:SetAttribute("CompactHud", compact)
        gui:SetAttribute("TopHudRails", compact and size.X >= 720 * scale.Scale)
    end
    update()
    local changed = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
    gui.Destroying:Connect(function()
        changed:Disconnect()
    end)
end
