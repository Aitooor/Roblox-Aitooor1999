--!strict
-- Per-frame camera update dispatcher.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)
local CustomView = require(script.Parent.CustomView)
local ModeDefaults = require(script.Parent.ModeDefaults)
local ScriptableView = require(script.Parent.ScriptableView)

local RenderStep = {}

function RenderStep.run(api: any, player: Player, dt: number)
    if not api.running then
        return
    end
    local mode: CameraSpec.CameraMode = api.getMode()
    local cam = Workspace.CurrentCamera
    local char = player.Character
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil

    if not cam or not root or not root:IsA("BasePart") then
        return
    end

    if ModeDefaults.isScriptableMode(mode) then
        ScriptableView.step(api, cam, root, mode, dt)
    else
        CustomView.step(api, cam, root, hum, mode, dt)
    end
end

return RenderStep
