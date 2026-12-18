--!strict
-- Compact golden Luck pill HUD with TweenService surge glow pulse.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local LuckHud = {}

export type HudHandles = {
    gui: ScreenGui,
    pill: Frame,
    stroke: UIStroke,
    label: TextLabel,
    pulseTween: Tween?,
}

local GOLD = Color3.fromRGB(255, 204, 48)
local SURGE_GOLD = Color3.fromRGB(255, 232, 110)
local BG_DARK = Color3.fromRGB(28, 22, 12)
local PULSE_INFO = TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local function formatClock(seconds: number): string
    local total = math.max(0, math.floor(seconds))
    return string.format("%02d:%02d", math.floor(total / 60), total % 60)
end

function LuckHud.formatText(payload: any): string
    local total = if type(payload.Total) == "number" then payload.Total else 1
    if payload.SurgeActive == true then
        local label = if type(payload.SurgeLabel) == "string" and payload.SurgeLabel ~= ""
            then payload.SurgeLabel
            else "SUPER LUCK!"
        local rem = if type(payload.SurgeRemaining) == "number" then payload.SurgeRemaining else 0
        return string.format("%s x%.1f %s", label, total, formatClock(rem))
    end
    return string.format("LUCK x%.1f", total)
end

function LuckHud.build(): HudHandles
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "LuckMeterHud", false, false

    local pill = Instance.new("Frame")
    pill.Name, pill.Position, pill.Size = "LuckPill", UDim2.fromOffset(16, 16), UDim2.fromOffset(210, 34)
    pill.BackgroundColor3, pill.BackgroundTransparency, pill.BorderSizePixel = BG_DARK, 0.12, 0
    pill.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius, corner.Parent = UDim.new(1, 0), pill

    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Parent = GOLD, 1.5, 0.15, pill

    local label = Instance.new("TextLabel")
    label.Name, label.BackgroundTransparency, label.Size = "LuckLabel", 1, UDim2.fromScale(1, 1)
    label.Font, label.TextSize, label.TextColor3, label.Text = Enum.Font.GothamBold, 13, GOLD, "LUCK x1.0"
    label.Parent = pill

    local player = Players.LocalPlayer
    if player then
        gui.Parent = player:WaitForChild("PlayerGui")
    end

    return { gui = gui, pill = pill, stroke = stroke, label = label, pulseTween = nil }
end

local function setPulse(handles: HudHandles, active: boolean)
    if active and not handles.pulseTween then
        handles.stroke.Color = SURGE_GOLD
        handles.label.TextColor3 = SURGE_GOLD
        local tween = TweenService:Create(handles.stroke, PULSE_INFO, { Thickness = 3.2, Transparency = 0 })
        handles.pulseTween = tween
        tween:Play()
    elseif not active and handles.pulseTween then
        handles.pulseTween:Cancel()
        handles.pulseTween = nil
        handles.stroke.Color = GOLD
        handles.stroke.Thickness = 1.5
        handles.stroke.Transparency = 0.15
        handles.label.TextColor3 = GOLD
    end
end

function LuckHud.apply(handles: HudHandles, payload: any)
    if type(payload) ~= "table" then
        return
    end
    handles.label.Text = LuckHud.formatText(payload)
    setPulse(handles, payload.SurgeActive == true)
end

function LuckHud.destroy(handles: HudHandles)
    setPulse(handles, false)
    handles.gui:Destroy()
end

return LuckHud
