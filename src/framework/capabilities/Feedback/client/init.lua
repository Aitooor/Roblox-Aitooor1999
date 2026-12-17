--!strict
-- Feedback (client): builds the HUD panel, HP bar, wave banner, and toast stack from the game's
-- config and exposes notify/setStat/announce. It only reflects state; it never decides it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Panel = require(ReplicatedStorage.Framework.Capability.Feedback.Panel)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Toasts = require(ReplicatedStorage.Framework.Capability.Feedback.Toasts)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local REFRESH_SECONDS = 0.1
local DEFAULT_TOASTS = { Capacity = 4, Ttl = 3 }
local ANNOUNCE_SECONDS = 2.6

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

type State = {
    gui: ScreenGui,
    theme: Theme.Spec,
    queue: any,
    stack: ScrollingFrame,
    labels: { [string]: TextLabel },
    suffixes: { [string]: string },
    rendered: { [number]: TextLabel },
    hpFill: Frame,
    hpText: TextLabel,
    hpTween: Tween?,
    bannerFrame: Frame,
    bannerTitle: TextLabel,
    bannerSubtitle: TextLabel,
    bannerGen: number,
    connections: { RBXScriptConnection },
    charConnections: { RBXScriptConnection },
    running: boolean,
}

local Feedback = { Id = "Feedback" }
local state: State? = nil

local function settingsFrom(config: any): any
    local feedback = if type(config) == "table" then config.Feedback else nil
    if type(feedback) ~= "table" then
        return { Title = nil, Rows = nil, Toasts = DEFAULT_TOASTS }
    end
    local toasts = feedback.Toasts
    if type(toasts) ~= "table" then
        toasts = DEFAULT_TOASTS
    end
    return {
        Title = feedback.Title,
        Rows = feedback.Rows,
        Toasts = {
            Capacity = tonumber(toasts.Capacity) or DEFAULT_TOASTS.Capacity,
            Ttl = tonumber(toasts.Ttl) or DEFAULT_TOASTS.Ttl,
        },
    }
end

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function cornerRadius(theme: Theme.Spec, offset: number?): UDim
    if theme.Style == "Cyber" then
        return UDim.new(0, 2)
    end
    return UDim.new(0, math.max(4, theme.Corner + (offset or 0)))
end

-- Tears the HUD down and stops the refresh loop. Safe to call when nothing is up.
local function teardown()
    local current = state
    if not current then
        return
    end
    current.running = false
    for _, conn in ipairs(current.charConnections) do
        conn:Disconnect()
    end
    current.charConnections = {}
    for _, conn in ipairs(current.connections) do
        conn:Disconnect()
    end
    current.connections = {}
    if current.hpTween then
        current.hpTween:Cancel()
        current.hpTween = nil
    end
    for _, label in pairs(current.rendered) do
        label:Destroy()
    end
    current.rendered = {}
    current.gui:Destroy()
    state = nil
end

local function newLabel(parent: Instance, order: number, size: number, color: Color3, font: Enum.Font): TextLabel
    local label = Instance.new("TextLabel")
    label.LayoutOrder = order
    label.BackgroundTransparency = 1
    label.AutomaticSize = Enum.AutomaticSize.X
    label.Size = UDim2.fromOffset(0, size + 8)
    label.Font = font
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextSize = size
    label.TextColor3 = color
    label.Text = ""
    label.Parent = parent
    return label
end

local function buildPanel(gui: ScreenGui, title: string, theme: Theme.Spec): Frame
    local panel = Instance.new("Frame")
    panel.Name = "Stats"
    panel.AnchorPoint = Vector2.new(0.5, 0)
    panel.Position = UDim2.new(0.5, 0, 0, 12)
    panel.AutomaticSize = Enum.AutomaticSize.XY
    panel.Size = UDim2.fromOffset(0, 44)
    panel.BackgroundColor3 = colour(theme.Background)
    panel.BackgroundTransparency = 0.08
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = cornerRadius(theme, 2)
    corner.Parent = panel

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 215)),
    })
    gradient.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = colour(theme.Accent)
    stroke.Thickness = theme.StrokeThickness
    stroke.Transparency = 0.2
    stroke.Parent = panel

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 16)
    padding.PaddingTop = UDim.new(0, 6)
    padding.PaddingRight = UDim.new(0, 16)
    padding.PaddingBottom = UDim.new(0, 6)
    padding.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 16)
    layout.Parent = panel

    local titleLabel = newLabel(panel, 1, 15, colour(theme.Text), fontEnum(theme.Font))
    titleLabel.Text = string.upper(title)

    return panel
end

local function newToast(parent: Instance, text: string, order: number, theme: Theme.Spec): TextLabel
    local label = Instance.new("TextLabel")
    label.BackgroundColor3 = colour(theme.Surface)
    label.BackgroundTransparency = 0.15
    label.BorderSizePixel = 0
    label.TextColor3 = colour(theme.Text)
    label.Font = fontEnum(theme.Font)
    label.TextSize = 18
    label.LayoutOrder = order
    label.Size = UDim2.new(1, 0, 0, 34)
    label.Text = text
    label.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = cornerRadius(theme, -2)
    corner.Parent = label

    if theme.StrokeThickness > 0 then
        local stroke = Instance.new("UIStroke")
        stroke.Color = colour(theme.Accent)
        stroke.Thickness = math.max(1, theme.StrokeThickness * 0.5)
        stroke.Transparency = 0.35
        stroke.Parent = label
    end

    return label
end

local function buildHealthBar(gui: ScreenGui, theme: Theme.Spec): (Frame, TextLabel)
    local frame = Instance.new("Frame")
    frame.Name = "HealthBar"
    frame.AnchorPoint = Vector2.new(0.5, 1)
    frame.Position = UDim2.new(0.5, 0, 1, -24)
    frame.Size = UDim2.fromOffset(280, 26)
    frame.BackgroundColor3 = colour(theme.Background)
    frame.BackgroundTransparency = 0.08
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = cornerRadius(theme, 0)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = colour(theme.Accent)
    stroke.Thickness = theme.StrokeThickness
    stroke.Transparency = 0.2
    stroke.Parent = frame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 3)
    pad.PaddingRight = UDim.new(0, 3)
    pad.PaddingTop = UDim.new(0, 3)
    pad.PaddingBottom = UDim.new(0, 3)
    pad.Parent = frame

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Size = UDim2.fromScale(1, 1)
    track.BackgroundColor3 = colour(theme.Surface)
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.Parent = frame

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = cornerRadius(theme, -2)
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = Color3.fromRGB(72, 208, 128)
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = cornerRadius(theme, -2)
    fillCorner.Parent = fill

    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "Label"
    textLabel.Size = UDim2.fromScale(1, 1)
    textLabel.BackgroundTransparency = 1
    textLabel.Font = fontEnum(theme.Font)
    textLabel.TextSize = 14
    textLabel.TextColor3 = colour(theme.Text)
    textLabel.Text = "100 / 100"
    textLabel.ZIndex = 2
    textLabel.Parent = track

    local textStroke = Instance.new("UIStroke")
    textStroke.Color = Color3.fromRGB(0, 0, 0)
    textStroke.Thickness = 1
    textStroke.Transparency = 0.4
    textStroke.Parent = textLabel

    return fill, textLabel
end

local function buildBanner(gui: ScreenGui, theme: Theme.Spec): (Frame, TextLabel, TextLabel)
    local banner = Instance.new("Frame")
    banner.Name = "AnnounceBanner"
    banner.AnchorPoint = Vector2.new(0.5, 0)
    banner.Position = UDim2.new(0.5, 0, 0, 86)
    banner.Size = UDim2.fromOffset(460, 82)
    banner.BackgroundColor3 = colour(theme.Background)
    banner.BackgroundTransparency = 0.1
    banner.BorderSizePixel = 0
    banner.Visible = false
    banner.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = cornerRadius(theme, 2)
    corner.Parent = banner

    local stroke = Instance.new("UIStroke")
    stroke.Color = colour(theme.Accent)
    stroke.Thickness = theme.StrokeThickness
    stroke.Transparency = 0.15
    stroke.Parent = banner

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Position = UDim2.fromOffset(12, 10)
    titleLabel.Size = UDim2.new(1, -24, 0, 36)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = fontEnum(theme.Font)
    titleLabel.TextSize = 26
    titleLabel.TextColor3 = colour(theme.Accent)
    titleLabel.Text = ""
    titleLabel.Parent = banner

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Name = "Subtitle"
    subtitleLabel.Position = UDim2.fromOffset(12, 46)
    subtitleLabel.Size = UDim2.new(1, -24, 0, 24)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Font = fontEnum(theme.Font)
    subtitleLabel.TextSize = 16
    subtitleLabel.TextColor3 = colour(theme.Text)
    subtitleLabel.Text = ""
    subtitleLabel.Parent = banner

    return banner, titleLabel, subtitleLabel
end

local function buildHud(
    spec: Panel.Spec,
    theme: Theme.Spec
): (
    ScreenGui,
    { [string]: TextLabel },
    ScrollingFrame,
    Frame,
    TextLabel,
    Frame,
    TextLabel,
    TextLabel
)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "Feedback"
    gui.ResetOnSpawn = false
    -- Not ignored: the stats must not sit under the platform top bar, which is where they were
    -- unreadable.
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local panel = buildPanel(gui, spec.Title, theme)
    local font = fontEnum(theme.Font)

    local labels: { [string]: TextLabel } = {}
    for index, row in ipairs(spec.Rows) do
        local color = Color3.fromRGB(row.Color[1], row.Color[2], row.Color[3])
        local chip = Instance.new("Frame")
        chip.Name = `Chip_{row.Id}`
        chip.LayoutOrder = index + 1
        chip.AutomaticSize = Enum.AutomaticSize.X
        chip.Size = UDim2.fromOffset(0, 30)
        chip.BackgroundColor3 = colour(theme.Surface)
        chip.BackgroundTransparency = 0.2
        chip.BorderSizePixel = 0
        chip.Parent = panel

        local chipCorner = Instance.new("UICorner")
        chipCorner.CornerRadius = cornerRadius(theme, -2)
        chipCorner.Parent = chip

        local chipPad = Instance.new("UIPadding")
        chipPad.PaddingLeft = UDim.new(0, 10)
        chipPad.PaddingRight = UDim.new(0, 10)
        chipPad.Parent = chip

        local label = newLabel(chip, 1, math.min(row.Size, 18), color, font)
        label.Size = UDim2.fromScale(0, 1)
        label.Text = `0 {row.Label}`
        labels[row.Id] = label
    end

    local stack = Instance.new("ScrollingFrame")
    stack.Name = "Toasts"
    stack.AnchorPoint = Vector2.new(0.5, 0)
    stack.Position = UDim2.new(0.5, 0, 0, 74)
    stack.Size = UDim2.fromOffset(380, 200)
    stack.BackgroundTransparency = 1
    stack.BorderSizePixel = 0
    stack.ScrollBarThickness = 0
    stack.CanvasSize = UDim2.new()
    stack.Parent = gui

    local stackLayout = Instance.new("UIListLayout")
    stackLayout.SortOrder = Enum.SortOrder.LayoutOrder
    stackLayout.Padding = UDim.new(0, 6)
    stackLayout.Parent = stack

    local hpFill, hpText = buildHealthBar(gui, theme)
    local bannerFrame, bannerTitle, bannerSubtitle = buildBanner(gui, theme)

    return gui, labels, stack, hpFill, hpText, bannerFrame, bannerTitle, bannerSubtitle
end

local function healthColor(ratio: number): Color3
    if ratio > 0.5 then
        return Color3.fromRGB(72, 208, 128)
    elseif ratio > 0.25 then
        return Color3.fromRGB(240, 184, 64)
    end
    return Color3.fromRGB(235, 78, 78)
end

local function updateHealth(current: State, health: number, maxHealth: number)
    local safeMax = math.max(1, maxHealth)
    local ratio = math.clamp(health / safeMax, 0, 1)
    current.hpText.Text = `{math.ceil(math.max(0, health))} / {math.ceil(safeMax)}`

    if current.hpTween then
        current.hpTween:Cancel()
    end
    local tween = TweenService:Create(
        current.hpFill,
        TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.fromScale(ratio, 1), BackgroundColor3 = healthColor(ratio) }
    )
    current.hpTween = tween
    tween:Play()
end

local function bindCharacter(current: State, character: Model)
    for _, conn in ipairs(current.charConnections) do
        conn:Disconnect()
    end
    current.charConnections = {}

    task.spawn(function()
        local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
        if not humanoid or not humanoid:IsA("Humanoid") or state ~= current or not current.running then
            return
        end
        updateHealth(current, humanoid.Health, humanoid.MaxHealth)

        table.insert(
            current.charConnections,
            humanoid.HealthChanged:Connect(function(newHealth: number)
                updateHealth(current, newHealth, humanoid.MaxHealth)
            end)
        )
        table.insert(
            current.charConnections,
            humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(function()
                updateHealth(current, humanoid.Health, humanoid.MaxHealth)
            end)
        )
    end)
end

function Feedback.Init(ctx: any): any
    teardown()

    local theme = Theme.normalise(ctx.Config)
    local settings = settingsFrom(ctx.Config)
    local spec = Panel.normalise({ Title = settings.Title, Rows = settings.Rows })
    local gui, labels, stack, hpFill, hpText, bannerFrame, bannerTitle, bannerSubtitle = buildHud(spec, theme)

    local suffixes: { [string]: string } = {}
    for _, row in ipairs(spec.Rows) do
        suffixes[row.Id] = row.Label
    end

    local current: State = {
        gui = gui,
        theme = theme,
        queue = Toasts.new({
            capacity = settings.Toasts.Capacity,
            ttl = settings.Toasts.Ttl,
        }),
        stack = stack,
        labels = labels,
        suffixes = suffixes,
        rendered = {},
        hpFill = hpFill,
        hpText = hpText,
        hpTween = nil,
        bannerFrame = bannerFrame,
        bannerTitle = bannerTitle,
        bannerSubtitle = bannerSubtitle,
        bannerGen = 0,
        connections = {},
        charConnections = {},
        running = true,
    }
    state = current

    local player = Players.LocalPlayer
    if player.Character then
        bindCharacter(current, player.Character)
    end
    table.insert(
        current.connections,
        player.CharacterAdded:Connect(function(character: Model)
            bindCharacter(current, character)
        end)
    )

    return {
        notify = function(text: string)
            if state == current then
                current.queue:push(text)
            end
        end,
        setStat = function(id: string, value: number)
            if state ~= current then
                return
            end
            local label = current.labels[id]
            local suffix = current.suffixes[id]
            if label and suffix then
                label.Text = `{Util.formatNumber(value)} {suffix}`
            end
        end,
        announce = function(title: string, subtitle: string?)
            if state ~= current then
                return
            end
            current.bannerGen += 1
            local gen = current.bannerGen
            current.bannerTitle.Text = title
            local sub = subtitle or ""
            current.bannerSubtitle.Text = sub
            current.bannerSubtitle.Visible = sub ~= ""
            current.bannerFrame.Visible = true
            task.delay(ANNOUNCE_SECONDS, function()
                if state == current and current.bannerGen == gen then
                    current.bannerFrame.Visible = false
                end
            end)
        end,
    }
end

function Feedback.Start(_ctx: any, _api: any)
    local current = state
    if not current then
        return
    end

    task.spawn(function()
        while current.running do
            local dt = task.wait(REFRESH_SECONDS)
            current.queue:tick(dt)

            local live: { [number]: boolean } = {}
            local liveList = current.queue:active()
            for index, toast in ipairs(liveList) do
                live[toast.id] = true
                local label = current.rendered[toast.id]
                if not label then
                    label = newToast(current.stack, toast.text, index, current.theme)
                    current.rendered[toast.id] = label
                end
                -- Newest first: keep the order in step with the queue.
                label.LayoutOrder = index
            end
            for id, label in pairs(current.rendered) do
                if not live[id] then
                    label:Destroy()
                    current.rendered[id] = nil
                end
            end
        end
    end)
end

function Feedback.Destroy()
    teardown()
end

return Feedback
