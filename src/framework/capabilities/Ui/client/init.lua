--!strict
-- Ui (client): the one screen the player opens. The shell is built **once** from the pure theme, and
-- each capability fills its own tab through `render`. The screen decides nothing: it draws the rows it
-- is handed, and a click goes back to whoever handed them over.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Menu = require(ReplicatedStorage.Framework.Capability.Ui.Menu)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Ui = { Id = "Ui" }

local OPEN_SECONDS = 0.18
local BASE_VIEWPORT = 900
local ORNATE_GOLD = Color3.fromRGB(218, 178, 84)

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

type RowView = {
    frame: Frame,
    label: TextLabel,
    value: TextLabel,
    button: TextButton,
}

type State = {
    gui: ScreenGui,
    scale: UIScale,
    backdrop: TextButton,
    toggle: TextButton,
    closeBtn: TextButton,
    panel: Frame,
    strip: ScrollingFrame,
    list: ScrollingFrame,
    title: TextLabel,
    theme: Theme.Spec,
    tabs: { Menu.Tab },
    tabButtons: { [string]: TextButton },
    views: { [string]: { [string]: RowView } },
    handlers: { [string]: (string) -> () },
    selected: string?,
    open: boolean,
    inputConn: RBXScriptConnection?,
}

local state: State? = nil

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function darken(channels: Theme.Channel, factor: number): Color3
    return Color3.fromRGB(
        math.floor(channels[1] * factor),
        math.floor(channels[2] * factor),
        math.floor(channels[3] * factor)
    )
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function resolvedRadius(theme: Theme.Spec, radius: number?): number
    if theme.Style == "Cyber" then
        return 0
    end
    return math.max(0, radius or theme.Corner)
end

local function addStroke(instance: Instance, theme: Theme.Spec, color: Color3, transparency: number?)
    if theme.StrokeThickness <= 0 and theme.Style ~= "Cyber" and theme.Style ~= "Ornate" then
        return
    end
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
    stroke.Transparency = transparency or 0.25
    stroke.Parent = instance
end

local function style(instance: Instance, theme: Theme.Spec, surface: Theme.Channel, radius: number?)
    local frame = instance :: any
    frame.BackgroundColor3 = colour(surface)
    frame.BackgroundTransparency = 0
    frame.BorderSizePixel = 0

    local r = resolvedRadius(theme, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, r)
    corner.Parent = instance

    if theme.Style == "Chunky" then
        local lip = Instance.new("Frame")
        lip.Name = "BottomLip"
        lip.AnchorPoint = Vector2.new(0, 1)
        lip.Position = UDim2.fromScale(0, 1)
        lip.Size = UDim2.new(1, 0, 0, 4)
        lip.BackgroundColor3 = darken(surface, 0.62)
        lip.BorderSizePixel = 0
        lip.ZIndex = 0
        lip.Parent = instance
        if r > 0 then
            local lipCorner = Instance.new("UICorner")
            lipCorner.CornerRadius = UDim.new(0, math.min(r, 4))
            lipCorner.Parent = lip
        end
    elseif theme.Style == "Cyber" then
        addStroke(instance, theme, colour(theme.Accent), 0.15)
    elseif theme.Style == "Ornate" then
        addStroke(instance, theme, ORNATE_GOLD, 0.2)
    end
end

local function text(instance: TextLabel | TextButton, size: number, tone: Theme.Channel, fontName: Theme.FontName)
    instance.Font = fontEnum(fontName)
    instance.TextSize = size
    instance.TextColor3 = colour(tone)
    instance.BackgroundTransparency = 1
    instance.TextXAlignment = Enum.TextXAlignment.Left
end

-- A device that is not 900 points tall still gets readable, tappable controls: the whole screen is
-- scaled, and the scale never goes below one so a touch target stays at least 44 points.
local function scaleFor(viewport: Vector2): number
    return math.clamp(viewport.Y / BASE_VIEWPORT, 1, 1.5)
end

local function buildRow(theme: Theme.Spec, parent: Instance): RowView
    local frame = Instance.new("Frame")
    frame.Name = "Row"
    frame.Size = UDim2.new(1, 0, 0, theme.RowHeight)
    frame.LayoutOrder = 0
    style(frame, theme, { theme.Surface[1] + 8, theme.Surface[2] + 8, theme.Surface[3] + 12 })

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(0.55, 1)
    label.Position = UDim2.fromOffset(12, 0)
    label.Text = ""
    text(label, theme.TextSize, theme.Text, theme.Font)
    label.Parent = frame

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(0.45, -132, 1, 0)
    value.Position = UDim2.fromScale(0.55, 0)
    value.Text = ""
    text(value, theme.TextSize, theme.Muted, theme.Font)
    value.Parent = frame

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(112, theme.RowHeight - 12)
    button.Position = UDim2.new(1, -124, 0.5, -(theme.RowHeight - 12) / 2)
    button.Text = ""
    button.AutoButtonColor = true
    button.Selectable = true
    text(button, theme.ButtonSize, theme.Text, theme.Font)
    button.TextXAlignment = Enum.TextXAlignment.Center
    style(button, theme, theme.Accent, theme.Corner - 2)
    button.Parent = frame

    frame.Parent = parent
    return { frame = frame, label = label, value = value, button = button }
end

local function buildPanel(
    theme: Theme.Spec,
    parent: Instance
): (Frame, TextLabel, ScrollingFrame, ScrollingFrame, TextButton)
    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.fromScale(0.88, 0.74)
    panel.Visible = false
    style(panel, theme, theme.Background)

    local constraint = Instance.new("UISizeConstraint")
    constraint.MinSize = Vector2.new(320, 260)
    constraint.MaxSize = Vector2.new(720, 560)
    constraint.Parent = panel

    local strokeColor = if theme.Style == "Ornate" then ORNATE_GOLD else colour(theme.Accent)
    local stroke = Instance.new("UIStroke")
    stroke.Color = strokeColor
    stroke.Thickness = if theme.Style == "Chunky"
        then math.max(3, theme.StrokeThickness)
        elseif theme.Style == "Ornate" then math.max(2, theme.StrokeThickness)
        else theme.StrokeThickness
    stroke.Transparency = if theme.Style == "Cyber" then 0.05 else 0.25
    stroke.Parent = panel

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 224)),
    })
    gradient.Parent = panel

    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.fromScale(1, 1)
    content.BackgroundTransparency = 1
    content.Parent = panel

    if theme.Style == "Ornate" then
        local innerBorder = Instance.new("Frame")
        innerBorder.Name = "OrnateInner"
        innerBorder.Size = UDim2.new(1, -8, 1, -8)
        innerBorder.Position = UDim2.fromOffset(4, 4)
        innerBorder.BackgroundTransparency = 1
        innerBorder.ZIndex = 0
        innerBorder.Parent = panel

        local innerCorner = Instance.new("UICorner")
        innerCorner.CornerRadius = UDim.new(0, math.max(0, theme.Corner - 3))
        innerCorner.Parent = innerBorder

        local innerStroke = Instance.new("UIStroke")
        innerStroke.Color = colour(theme.Accent)
        innerStroke.Thickness = 1
        innerStroke.Transparency = 0.35
        innerStroke.Parent = innerBorder
    end

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, theme.Padding)
    padding.PaddingRight = UDim.new(0, theme.Padding)
    padding.PaddingTop = UDim.new(0, theme.Padding)
    padding.PaddingBottom = UDim.new(0, theme.Padding)
    padding.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, theme.Spacing)
    layout.Parent = content

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.LayoutOrder = 1
    header.Size = UDim2.new(1, 0, 0, theme.TitleSize + 12)
    header.BackgroundTransparency = 1
    header.Parent = content

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 1, 0)
    title.Text = theme.Title
    text(title, theme.TitleSize, theme.Text, theme.Font)
    title.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "Close"
    closeBtn.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.Position = UDim2.fromScale(1, 0.5)
    closeBtn.Size = UDim2.fromOffset(32, 32)
    closeBtn.Text = "X"
    closeBtn.Selectable = true
    text(closeBtn, theme.ButtonSize, theme.Text, theme.Font)
    closeBtn.TextXAlignment = Enum.TextXAlignment.Center
    style(closeBtn, theme, theme.Surface, theme.Corner)
    closeBtn.Parent = header

    local strip = Instance.new("ScrollingFrame")
    strip.Name = "TabStrip"
    strip.LayoutOrder = 2
    strip.Size = UDim2.new(1, 0, 0, theme.RowHeight - 4)
    strip.BackgroundTransparency = 1
    strip.BorderSizePixel = 0
    strip.ScrollBarThickness = 2
    strip.ScrollingDirection = Enum.ScrollingDirection.X
    strip.CanvasSize = UDim2.new()
    strip.AutomaticCanvasSize = Enum.AutomaticSize.X
    strip.Parent = content

    local stripLayout = Instance.new("UIListLayout")
    stripLayout.FillDirection = Enum.FillDirection.Horizontal
    stripLayout.SortOrder = Enum.SortOrder.LayoutOrder
    stripLayout.Padding = UDim.new(0, theme.Spacing)
    stripLayout.Parent = strip

    local list = Instance.new("ScrollingFrame")
    list.LayoutOrder = 3
    list.Size = UDim2.new(1, 0, 1, -(theme.TitleSize + 12) - (theme.RowHeight - 4) - theme.Spacing * 2)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 4
    list.CanvasSize = UDim2.new()
    list.AutomaticCanvasSize = Enum.AutomaticSize.Y
    list.Parent = content

    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, theme.Spacing)
    listLayout.Parent = list

    local listPadding = Instance.new("UIPadding")
    listPadding.PaddingRight = UDim.new(0, theme.Spacing)
    listPadding.Parent = list

    panel.Parent = parent
    return panel, title, strip, list, closeBtn
end

local function build(theme: Theme.Spec): State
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
    scale.Scale = scaleFor(gui.AbsoluteSize)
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

    local toggle = Instance.new("TextButton")
    toggle.Name = "Toggle"
    toggle.AnchorPoint = Vector2.new(1, 1)
    toggle.Position = UDim2.new(1, -24, 1, -24)
    toggle.Size = UDim2.fromOffset(148, 48)
    toggle.Text = theme.Title
    toggle.Selectable = true
    text(toggle, theme.ButtonSize + 2, theme.Text, theme.Font)
    toggle.TextXAlignment = Enum.TextXAlignment.Center
    style(toggle, theme, theme.Accent, 14)

    if theme.Style ~= "Cyber" and theme.Style ~= "Ornate" and theme.StrokeThickness > 0 then
        local toggleStroke = Instance.new("UIStroke")
        toggleStroke.Color = colour(theme.Text)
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

local function show(current: State, id: string)
    current.selected = id
    for _, tab in ipairs(current.tabs) do
        local button = current.tabButtons[tab.Id]
        local active = tab.Id == id
        button.TextColor3 = colour(if active then current.theme.Background else current.theme.Muted)
        button.BackgroundColor3 = colour(if active then current.theme.Accent else current.theme.Surface)
        for _, view in pairs(current.views[tab.Id] or {}) do
            view.frame.Visible = active
        end
    end
end

local function tabButton(current: State, tab: Menu.Tab, order: number): TextButton
    local theme = current.theme
    local button = Instance.new("TextButton")
    button.Name = tab.Id
    button.LayoutOrder = order
    button.Size = UDim2.fromOffset(72, theme.RowHeight - 10)
    button.AutomaticSize = Enum.AutomaticSize.X
    button.Text = tab.Label
    button.Selectable = true
    text(button, theme.ButtonSize, theme.Muted, theme.Font)
    button.TextXAlignment = Enum.TextXAlignment.Center
    style(button, theme, theme.Surface)

    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingLeft = UDim.new(0, 12)
    tabPadding.PaddingRight = UDim.new(0, 12)
    tabPadding.Parent = button
    button.Activated:Connect(function()
        show(current, tab.Id)
    end)
    button.Parent = current.strip
    return button
end

-- Only the tab set changes the strip: a state push updates the rows it already has.
local function syncTabs(current: State, spec: Menu.Spec)
    for order, tab in ipairs(spec.Tabs) do
        local existing = current.tabButtons[tab.Id]
        if existing then
            existing.Text = tab.Label
        else
            current.tabButtons[tab.Id] = tabButton(current, tab, order)
        end
        current.tabs[order] = tab
    end
end

local function syncRows(current: State, tab: Menu.Tab)
    local theme = current.theme
    local views = current.views[tab.Id]
    if not views then
        views = {}
        current.views[tab.Id] = views
    end

    local live: { [string]: boolean } = {}
    for order, row in ipairs(tab.Rows) do
        live[row.Id] = true
        local view = views[row.Id]
        if not view then
            view = buildRow(theme, current.list)
            views[row.Id] = view

            local id = row.Id
            view.button.Activated:Connect(function()
                local handler = current.handlers[tab.Id]
                if handler and view.button.Active then
                    handler(id)
                end
            end)
        end

        view.frame.LayoutOrder = order
        view.frame.Visible = current.selected == tab.Id
        view.label.Text = row.Label
        view.value.Text = row.Value
        view.button.Text = Menu.BUTTONS[row.Action]
        view.button.Visible = row.Action ~= "none"
        view.button.Active = row.Enabled
        view.button.Selectable = row.Enabled
        view.button.TextColor3 = colour(if row.Enabled then theme.Text else theme.Disabled)
        view.button.BackgroundColor3 = colour(if row.Enabled then theme.Accent else theme.Surface)
    end

    for id, view in pairs(views) do
        if not live[id] then
            view.frame:Destroy()
            views[id] = nil
        end
    end
end

-- A gamepad needs somewhere to start, and the place changes with the screen: the toggle while the
-- menu is shut, the selected tab while it is open.
local function focus(current: State)
    local target = current.toggle
    if current.open then
        target = current.tabButtons[current.selected or ""] or select(2, next(current.tabButtons)) or current.toggle
    end
    GuiService.SelectedObject = target
end

local function setOpen(current: State, open: boolean)
    current.open = open
    current.backdrop.Visible = open
    if open then
        current.panel.Visible = true
        current.panel.BackgroundTransparency = 1
    end

    local tween = TweenService:Create(
        current.panel,
        TweenInfo.new(OPEN_SECONDS, Enum.EasingStyle.Quad),
        { BackgroundTransparency = if open then 0 else 1 }
    )
    tween:Play()
    if not open then
        tween.Completed:Once(function()
            if not current.open then
                current.panel.Visible = false
            end
        end)
    end
    focus(current)
end

function Ui.Init(ctx: any): any
    if state then
        state.gui:Destroy()
    end

    local theme = Theme.normalise(ctx.Config)
    local current = build(theme)
    state = current

    current.scale.Scale = scaleFor(current.gui.AbsoluteSize)
    current.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        current.scale.Scale = scaleFor(current.gui.AbsoluteSize)
    end)
    current.toggle.Activated:Connect(function()
        setOpen(current, not current.open)
    end)
    current.closeBtn.Activated:Connect(function()
        setOpen(current, false)
    end)
    current.backdrop.Activated:Connect(function()
        if current.open then
            setOpen(current, false)
        end
    end)
    current.inputConn = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
        if gameProcessed then
            return
        end
        if input.KeyCode == Enum.KeyCode.M then
            setOpen(current, not current.open)
        end
    end)
    GuiService.SelectedObject = current.toggle

    local api = {
        -- A capability fills its own tab: the first call for an id creates the tab, later calls
        -- update its rows, and the handler receives the id of the row that was pressed.
        render = function(id: string, label: string, rows: { any }, onRow: (string) -> ())
            local spec = Menu.normalise({ Title = theme.Title, Tabs = { { Id = id, Label = label, Rows = rows } } })
            local tab = spec.Tabs[1]
            current.handlers[id] = onRow
            syncTabs(current, spec)
            syncRows(current, tab)
            if current.selected == nil then
                show(current, id)
            end
        end,
        open = function()
            setOpen(current, true)
        end,
        close = function()
            setOpen(current, false)
        end,
        selectTab = function(id: string)
            if type(id) == "string" and id ~= "" and current.tabButtons[id] then
                show(current, id)
            end
        end,
        theme = theme,
    }

    -- A menu that can only ever be empty is a dead button: it always carries a HOW TO PLAY tab of
    -- its own, drawn from the game's `Config.Help` when it has one. It needs no server and no
    -- capability, so the screen answers the first question every player asks even before anything
    -- else fills a tab.
    local help = if type(ctx.Config) == "table" then ctx.Config.Help else nil
    local lines = if type(help) == "table" and type(help.Lines) == "table"
        then help.Lines
        else {
            "Move with WASD, jump with Space.",
            "Run into the glowing things to collect them.",
            "Spend coins on upgrades, claim the daily reward, climb the ranking.",
        }
    local helpRows: { any } = {}
    for index, line in ipairs(lines) do
        table.insert(helpRows, {
            Id = `help_{index}`,
            Label = tostring(line),
            Value = "",
            Action = "none",
            Enabled = false,
        })
    end
    api.render(
        "help",
        if type(help) == "table" and type(help.Title) == "string" then help.Title else "HOW TO PLAY",
        helpRows,
        function() end
    )

    return api
end

function Ui.Destroy(_ctx: any, _api: any)
    local current = state
    if not current then
        return
    end
    -- Give the gamepad back to the game before the screen goes.
    if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(current.gui) then
        GuiService.SelectedObject = nil
    end
    if current.inputConn then
        current.inputConn:Disconnect()
        current.inputConn = nil
    end
    current.gui:Destroy()
    state = nil
end

return Ui
