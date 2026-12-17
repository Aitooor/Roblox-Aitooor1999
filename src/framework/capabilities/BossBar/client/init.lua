--!strict
-- BossBar (client): themed top-center Boss HP bar below the HUD when a Boss is active.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.BossBar.Spec)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local BossBar = { Id = "BossBar" }
local DEFINITION = { Folder = "BossBar", Events = { "State" }, Functions = {} }

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local function colour(channels: { number }): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function buildBar(spec: Spec.Config, theme: Theme.Spec): (ScreenGui, Frame, TextLabel, Frame, TextLabel)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "BossBar"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local font = fontEnum(theme.Font)
    local radius = if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner)

    local container = Instance.new("Frame")
    container.Name = "BossFrame"
    container.AnchorPoint = Vector2.new(0.5, 0)
    container.Position = UDim2.new(0.5, 0, 0, 68)
    container.Size = UDim2.fromOffset(spec.Width, 42)
    container.BackgroundColor3 = colour(theme.Background)
    container.BackgroundTransparency = 0.08
    container.BorderSizePixel = 0
    container.Visible = false
    container.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = container

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = colour(spec.BarColor)
        stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
        stroke.Transparency = 0.2
        stroke.Parent = container
    end

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "BossTitle"
    titleLabel.Position = UDim2.fromOffset(10, 2)
    titleLabel.Size = UDim2.new(1, -20, 0, 16)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = font
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = colour(theme.Text)
    titleLabel.Text = spec.Title
    titleLabel.Parent = container

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Position = UDim2.fromOffset(8, 20)
    track.Size = UDim2.new(1, -16, 0, 16)
    track.BackgroundColor3 = colour(theme.Surface)
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Parent = container

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(0, math.max(2, radius - 2))
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = colour(spec.BarColor)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, math.max(2, radius - 2))
    fillCorner.Parent = fill

    local hpLabel = Instance.new("TextLabel")
    hpLabel.Name = "HpLabel"
    hpLabel.Size = UDim2.fromScale(1, 1)
    hpLabel.BackgroundTransparency = 1
    hpLabel.Font = font
    hpLabel.TextSize = 12
    hpLabel.TextColor3 = colour(theme.Text)
    hpLabel.Text = ""
    hpLabel.ZIndex = 2
    hpLabel.Parent = track

    return gui, container, titleLabel, fill, hpLabel
end

function BossBar.Init(ctx: any): any
    local spec = Spec.resolve(ctx.Config)
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent

    local gui, container, titleLabel, fill, hpLabel = buildBar(spec, theme)

    local conn = stateEvent.OnClientEvent:Connect(function(payload: any)
        if type(payload) ~= "table" or not payload.active then
            container.Visible = false
            return
        end
        local hp = if type(payload.hp) == "number" then payload.hp else 0
        local maxHp = if type(payload.maxHp) == "number" then payload.maxHp else 0
        local name = if type(payload.name) == "string" and payload.name ~= "" then payload.name else spec.Title

        titleLabel.Text = name
        fill.Size = UDim2.fromScale(Spec.progress(hp, maxHp), 1)
        hpLabel.Text = Spec.formatHp(hp, maxHp)
        container.Visible = true
    end)

    return {
        gui = gui,
        connection = conn,
    }
end

function BossBar.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
    if api.gui then
        api.gui:Destroy()
        api.gui = nil
    end
end

return BossBar
