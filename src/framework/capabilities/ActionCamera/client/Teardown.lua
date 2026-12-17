--!strict
-- Restores camera/player state and releases resources.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Teardown = {}

function Teardown.run(api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.ring then
        api.ring:Destroy()
        api.ring = nil
    end
    if api.camGui then
        api.camGui:Destroy()
        api.camGui = nil
    end
    local cam = Workspace.CurrentCamera
    if cam then
        cam.CameraType = Enum.CameraType.Custom
    end
    local player = Players.LocalPlayer
    if player then
        player.CameraMode = Enum.CameraMode.Classic
        local char = player.Character
        local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
        if hum then
            hum.CameraOffset = Vector3.zero
        end
    end
end

return Teardown
