--!strict
-- Builds and tears down the Tutorial onboarding objective pill ScreenGui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local PillWidgets = require(script.Parent.PillWidgets)
local Style = require(script.Parent.Style)

local PillView = {}

export type UiState = {
    gui: ScreenGui,
    pill: Frame,
    header: TextLabel,
    description: TextLabel,
    dismissBtn: TextButton,
    connections: { RBXScriptConnection },
    cleaned: boolean,
}

function PillView.cleanup(uiState: UiState?)
    if not uiState or uiState.cleaned then
        return
    end
    uiState.cleaned = true
    for _, conn in ipairs(uiState.connections) do
        conn:Disconnect()
    end
    uiState.connections = {}
    uiState.gui:Destroy()
end

function PillView.build(theme: Theme.Spec): UiState
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local gui = Instance.new("ScreenGui")
    gui.Name = "Tutorial"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 15
    gui.Parent = playerGui

    local pill = Instance.new("Frame")
    pill.Name = "ObjectivePill"
    pill.Position = UDim2.fromOffset(16, 120)
    pill.Size = UDim2.fromOffset(252, 62)
    pill.BackgroundColor3 = Style.colour(theme.Background)
    pill.BackgroundTransparency = 0.08
    pill.BorderSizePixel = 0
    pill.Visible = false
    pill.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, if theme.Style == "Cyber" then 2 else math.max(6, theme.Corner))
    corner.Parent = pill

    local stroke = Instance.new("UIStroke")
    stroke.Color = Style.colour(theme.Accent)
    stroke.Thickness = math.max(1, theme.StrokeThickness)
    stroke.Transparency = 0.2
    stroke.Parent = pill

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.PaddingTop = UDim.new(0, 7)
    padding.PaddingBottom = UDim.new(0, 7)
    padding.Parent = pill

    return {
        gui = gui,
        pill = pill,
        header = PillWidgets.createHeader(pill, theme),
        description = PillWidgets.createDescription(pill, theme),
        dismissBtn = PillWidgets.createDismissButton(pill, theme),
        connections = {},
        cleaned = false,
    }
end

return PillView
