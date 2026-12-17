--!strict
-- ActionCamera (client): multi-view camera (TopDown, Isometric, ThirdPerson, OverShoulder,
-- ThirdPersonWide, FirstPerson, FirstPersonBob) with ground aim ring and optional view switcher.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraSpec = require(ReplicatedStorage.Framework.Capability.ActionCamera.CameraSpec)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local AimRing = require(script.AimRing)
local CamButton = require(script.CamButton)
local Controls = require(script.Controls)
local ModeDefaults = require(script.ModeDefaults)
local Teardown = require(script.Teardown)

local ActionCamera = { Id = "ActionCamera" }

function ActionCamera.Init(ctx: any): any
    local spec = CameraSpec.resolve(ctx.Config)
    local theme = Theme.normalise(ctx.Config)
    local ring = if spec.ShowAimRing then AimRing.make(spec.RingRadius) else nil

    local camGui: ScreenGui? = nil
    local camBtn: TextButton? = nil
    if spec.AllowSwitch then
        local g, b = CamButton.build(theme)
        camGui = g
        camBtn = b
    end

    local currentMode: CameraSpec.CameraMode = spec.Mode
    local player = Players.LocalPlayer

    local api: any = {
        spec = spec,
        ring = ring,
        camGui = camGui,
        camBtn = camBtn,
        connections = {} :: { RBXScriptConnection },
        running = true,
        bobPhase = 0,
        feedback = nil :: any,
    }

    function api.setMode(mode: CameraSpec.CameraMode)
        if not CameraSpec.isValidMode(mode) then
            return
        end
        currentMode = mode
        ModeDefaults.apply(player, currentMode, spec)
    end

    function api.getMode(): CameraSpec.CameraMode
        return currentMode
    end

    return api
end

function ActionCamera.Start(ctx: any, api: any)
    Controls.bind(ctx, api)
end

function ActionCamera.Destroy(_ctx: any, api: any)
    Teardown.run(api)
end

return ActionCamera
