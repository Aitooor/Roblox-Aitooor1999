--!strict
-- Shell: the whole screen, built once from the theme (gui, scale, backdrop, toggle, panel).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Look = require(script.Parent.Look)
local Types = require(script.Parent.Types)
local buildPanel = require(script.Parent.PanelBuilder)

local function buildToggle(theme: Theme.Spec, root: Instance): TextButton
    local toggle = Instance.new("TextButton")
    toggle.Name = "Toggle"
    toggle.AnchorPoint = Vector2.new(1, 1)
    toggle.Position = UDim2.new(1, -24, 1, -24)
    toggle.Size = UDim2.fromOffset(148, 48)
    toggle.Text = theme.Title
    toggle.Selectable = true
    Look.text(toggle, theme.ButtonSize + 2, theme.Text, theme.Font)
    toggle.TextXAlignment = Enum.TextXAlignment.Center
    Look.style(toggle, theme, theme.Accent, 14)

    if theme.Style ~= "Cyber" and theme.Style ~= "Ornate" and theme.StrokeThickness > 0 then
        local toggleStroke = Instance.new("UIStroke")
        toggleStroke.Color = Look.colour(theme.Text)
        toggleStroke.Thickness = theme.StrokeThickness
        toggleStroke.Transparency = 0.35
        toggleStroke.Parent = toggle
    end

    local toggleGrad = Instance.new("UIGradient")
    toggleGrad.Rotation = 90
    toggleGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 205, 220)),
    })
    toggleGrad.Parent = toggle
    toggle.Parent = root
    return toggle
end

local function build(theme: Theme.Spec): Types.State
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "Ui"
    gui.ResetOnSpawn = false
    -- Not ignored: the menu keeps out of the top bar and of whatever the platform draws there.
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local root = Instance.new("Frame")
    root.Name = "Root"
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundTransparency = 1
    root.Parent = gui

    local scale = Instance.new("UIScale")
    scale.Scale = Look.scaleFor(gui.AbsoluteSize)
    scale.Parent = root

    local backdrop = Instance.new("TextButton")
    backdrop.Name = "Backdrop"
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.45
    backdrop.BorderSizePixel = 0
    backdrop.Text = ""
    backdrop.AutoButtonColor = false
    backdrop.Visible = false
    backdrop.Parent = root

    local toggle = buildToggle(theme, root)
    local panel, title, strip, list, closeBtn = buildPanel(theme, root)

    return {
        gui = gui,
        scale = scale,
        backdrop = backdrop,
        toggle = toggle,
        closeBtn = closeBtn,
        panel = panel,
        strip = strip,
        list = list,
        title = title,
        theme = theme,
        tabs = {},
        tabButtons = {},
        views = {},
        handlers = {},
        selected = nil,
        open = false,
        inputConn = nil,
    }
end

return build
