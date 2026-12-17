--!strict
-- Hotkey, button, respawn and render connections.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)
local RenderStep = require(script.Parent.RenderStep)

local MODE_LABELS: { [CameraSpec.CameraMode]: string } = {
    TopDown = "Top-Down",
    Isometric = "Isometric",
    ThirdPerson = "Third-Person",
    OverShoulder = "Over-Shoulder",
    ThirdPersonWide = "Third-Person Wide",
    FirstPerson = "First-Person",
    FirstPersonBob = "First-Person Bob",
}

local Controls = {}

function Controls.bind(ctx: any, api: any)
    local spec: CameraSpec.Spec = api.spec
    local player = Players.LocalPlayer
    api.feedback = ctx.get("Feedback")

    api.setMode(api.getMode())

    local function cycleView()
        local nextM = CameraSpec.nextMode(api.getMode(), spec.CycleModes)
        api.setMode(nextM)
        if api.feedback and api.feedback.notify then
            api.feedback.notify(`Camera: {MODE_LABELS[nextM] or nextM}`)
        end
    end

    if spec.AllowSwitch then
        if api.camBtn then
            table.insert(api.connections, (api.camBtn :: TextButton).Activated:Connect(cycleView))
        end
        table.insert(
            api.connections,
            UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
                if not gameProcessed and input.KeyCode == Enum.KeyCode.V then
                    cycleView()
                end
            end)
        )
    end

    table.insert(
        api.connections,
        player.CharacterAdded:Connect(function()
            if api.running then
                task.defer(function()
                    if api.running then
                        api.setMode(api.getMode())
                    end
                end)
            end
        end)
    )

    table.insert(
        api.connections,
        RunService.RenderStepped:Connect(function(dt: number)
            RenderStep.run(api, player, dt)
        end)
    )
end

return Controls
