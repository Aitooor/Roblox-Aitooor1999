--!strict
-- PopupView (client): animates scale-punch, arc rise, fade-out, auto-cleanup & max-active cap.

local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.FloatingText.Spec)
local buildPopup = require(script.Parent.PopupBuilder)

export type PopupPlayer = {
    spawn: (pos: Vector3, text: string, style: Spec.Style) -> (),
    destroy: () -> (),
}

local PopupView = {}

function PopupView.new(config: Spec.Config): PopupPlayer
    local active: { Part } = {}
    local activeTweens: { [Tween]: boolean } = {}

    local function removePart(part: Part)
        local idx = table.find(active, part)
        if idx then
            table.remove(active, idx)
        end
        if part.Parent then
            part:Destroy()
        end
    end

    local function trackTween(tween: Tween, onDone: (() -> ())?)
        activeTweens[tween] = true
        tween.Completed:Connect(function()
            activeTweens[tween] = nil
            if onDone then
                onDone()
            end
        end)
        tween:Play()
    end

    local function spawn(pos: Vector3, text: string, style: Spec.Style)
        while #active >= config.MaxActive do
            local oldest = table.remove(active, 1)
            if oldest and oldest.Parent then
                oldest:Destroy()
            end
        end
        local part, label, stroke, uiScale = buildPopup(pos, text, style)
        table.insert(active, part)

        local dx = (math.random() - 0.5) * 2.2
        local dz = (math.random() - 0.5) * 2.2
        local popInfo = TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local riseInfo = TweenInfo.new(config.Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        trackTween(TweenService:Create(uiScale, popInfo, { Scale = style.Scale * 1.25 }))
        trackTween(TweenService:Create(part, riseInfo, { Position = pos + Vector3.new(dx, config.RiseHeight, dz) }))

        task.delay(config.Duration * 0.45, function()
            if not part.Parent then
                return
            end
            local fadeInfo = TweenInfo.new(config.Duration * 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            trackTween(TweenService:Create(stroke, fadeInfo, { Transparency = 1 }))
            trackTween(TweenService:Create(uiScale, fadeInfo, { Scale = style.Scale * 0.85 }))
            trackTween(TweenService:Create(label, fadeInfo, { TextTransparency = 1 }), function()
                removePart(part)
            end)
        end)
    end

    local function destroy()
        for tween in pairs(activeTweens) do
            tween:Cancel()
        end
        activeTweens = {}
        for _, part in ipairs(active) do
            if part.Parent then
                part:Destroy()
            end
        end
        active = {}
    end

    return { spawn = spawn, destroy = destroy }
end

return PopupView
