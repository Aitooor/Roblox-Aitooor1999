--!strict
-- ComboHud: animates combo badge punch scale, tier colors, bar decay, and Fever pulse.

local TweenService = game:GetService("TweenService")

local ComboHudView = require(script.Parent.ComboHudView)

export type Handles = ComboHudView.Handles

local ComboHud = {}

local PUNCH_INFO = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local PULSE_INFO = TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local function tierColor(multiplier: number): Color3
    if multiplier >= 5 then
        return Color3.fromRGB(255, 200, 40)
    elseif multiplier >= 3 then
        return Color3.fromRGB(220, 75, 255)
    elseif multiplier >= 2 then
        return Color3.fromRGB(55, 195, 255)
    elseif multiplier >= 1.5 then
        return Color3.fromRGB(80, 235, 145)
    end
    return Color3.fromRGB(235, 240, 255)
end

function ComboHud.build(): Handles
    return ComboHudView.build()
end

function ComboHud.update(
    handles: Handles,
    count: number,
    multiplier: number,
    label: string,
    fever: boolean,
    punch: boolean
)
    if count <= 0 then
        handles.badge.Visible = false
        handles.feverBanner.Visible = false
        if handles.feverTween then
            handles.feverTween:Cancel()
            handles.feverTween = nil
        end
        return
    end

    local color = tierColor(multiplier)
    handles.badge.Visible = true
    handles.countLabel.Text = `{count} COMBO`
    handles.tierLabel.Text = label
    handles.tierLabel.TextColor3 = color
    handles.stroke.Color = color
    handles.barFill.BackgroundColor3 = color

    if punch then
        if handles.punchTween then
            handles.punchTween:Cancel()
        end
        handles.scale.Scale = 1.28
        local tween = TweenService:Create(handles.scale, PUNCH_INFO, { Scale = 1 })
        handles.punchTween = tween
        tween:Play()
    end

    handles.feverBanner.Visible = fever
    if fever and not handles.feverTween then
        handles.feverBanner.BackgroundTransparency = 0
        local tween = TweenService:Create(handles.feverBanner, PULSE_INFO, { BackgroundTransparency = 0.3 })
        handles.feverTween = tween
        tween:Play()
    elseif not fever and handles.feverTween then
        handles.feverTween:Cancel()
        handles.feverTween = nil
    end
end

function ComboHud.setProgress(handles: Handles, fraction: number)
    handles.barFill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
end

return ComboHud
