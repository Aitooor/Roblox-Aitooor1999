--!strict
-- ScreenJuice (client): non-blocking TweenService flash/vignette overlay and camera FOV punch.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local JuiceGui = require(script.Parent.JuiceGui)

local JuiceFx = {}

export type FxState = {
    handles: JuiceGui.GuiHandles,
    flashTween: Tween?,
    strokeTween: Tween?,
    fovTween: Tween?,
    restFov: number?,
}

local function cancelTween(tween: Tween?)
    if tween then
        tween:Cancel()
    end
end

function JuiceFx.create(): FxState
    return {
        handles = JuiceGui.create(),
        flashTween = nil,
        strokeTween = nil,
        fovTween = nil,
        restFov = nil,
    }
end

function JuiceFx.play(state: FxState, payload: any)
    if type(payload) ~= "table" or payload.enabled == false then
        return
    end
    local color = JuiceGui.toColor3(payload.color)
    local opacity = math.clamp(tonumber(payload.opacity) or 0.2, 0, 1)
    local duration = math.clamp(tonumber(payload.duration) or 0.18, 0.04, 2.0)
    local fovPunch = math.clamp(tonumber(payload.fovPunch) or 0, -25, 25)
    local isVignette = payload.vignette == true
    local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    cancelTween(state.flashTween)
    cancelTween(state.strokeTween)

    local flash = state.handles.flashFrame
    flash.BackgroundColor3 = color
    flash.BackgroundTransparency = 1 - (if isVignette then opacity * 0.25 else opacity)
    state.flashTween = TweenService:Create(flash, info, { BackgroundTransparency = 1 })(state.flashTween :: Tween)
        :Play()

    local stroke = state.handles.vignetteStroke
    if isVignette then
        stroke.Color = color
        stroke.Transparency = 1 - opacity
        state.strokeTween = TweenService:Create(stroke, info, { Transparency = 1 })(state.strokeTween :: Tween):Play()
    else
        stroke.Transparency = 1
    end

    local camera = Workspace.CurrentCamera
    if camera and math.abs(fovPunch) > 0.05 then
        if state.fovTween == nil then
            state.restFov = camera.FieldOfView
        else
            cancelTween(state.fovTween)
        end
        local baseFov = state.restFov or camera.FieldOfView
        camera.FieldOfView = math.clamp(baseFov + fovPunch, 40, 110)
        local tween = TweenService:Create(camera, info, { FieldOfView = baseFov })
        state.fovTween = tween
        tween.Completed:Connect(function(playbackState: Enum.PlaybackState)
            if playbackState == Enum.PlaybackState.Completed and state.fovTween == tween then
                state.fovTween = nil
                state.restFov = nil
            end
        end)
        tween:Play()
    end
end

function JuiceFx.destroy(state: FxState)
    cancelTween(state.flashTween)
    cancelTween(state.strokeTween)
    cancelTween(state.fovTween)
    state.flashTween, state.strokeTween, state.fovTween = nil, nil, nil
    local camera = Workspace.CurrentCamera
    if camera and state.restFov ~= nil then
        camera.FieldOfView = state.restFov
    end
    state.restFov = nil
    state.handles.gui:Destroy()
end

return JuiceFx
