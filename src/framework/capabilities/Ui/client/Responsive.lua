--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Layout = require(ReplicatedStorage.Framework.Capability.Ui.Layout)

return function(gui: ScreenGui)
    local scale = Instance.new("UIScale")
    scale.Parent = gui
    local cameraConnection: RBXScriptConnection? = nil
    local function bind()
        if cameraConnection then
            cameraConnection:Disconnect()
        end
        local camera = workspace.CurrentCamera
        if not camera then
            return
        end
        local function update()
            local size = camera.ViewportSize
            scale.Scale = Layout.scale(size.X, size.Y)
            gui:SetAttribute("CompactHud", size.Y < 550 or size.X < 760)
        end
        update()
        cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
    end
    bind()
    local changed = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bind)
    gui.Destroying:Connect(function()
        changed:Disconnect()
        if cameraConnection then
            cameraConnection:Disconnect()
        end
    end)
end
