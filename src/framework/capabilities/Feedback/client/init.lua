--!strict
-- Feedback (client): builds the HUD panel and the toast stack from the game's
-- config and exposes notify/setStat. It only reflects state; it never decides it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Panel = require(ReplicatedStorage.Framework.Capability.Feedback.Panel)
local Toasts = require(ReplicatedStorage.Framework.Capability.Feedback.Toasts)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local REFRESH_SECONDS = 0.1
local DEFAULT_TOASTS = { Capacity = 4, Ttl = 3 }

type State = {
    gui: ScreenGui,
    queue: any,
    stack: ScrollingFrame,
    labels: { [string]: TextLabel },
    suffixes: { [string]: string },
    rendered: { [number]: TextLabel },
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

-- Tears the HUD down and stops the refresh loop. Safe to call when nothing is up.
local function teardown()
    local current = state
    if not current then
        return
    end
    current.running = false
    for _, label in pairs(current.rendered) do
        label:Destroy()
    end
    current.rendered = {}
    current.gui:Destroy()
    state = nil
end

local function newLabel(parent: Instance, order: number, size: number, color: Color3): TextLabel
    local label = Instance.new("TextLabel")
    label.LayoutOrder = order
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, size + 4)
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextSize = size
    label.TextColor3 = color
    label.Text = ""
    label.Parent = parent
    return label
end

local function buildPanel(gui: ScreenGui, title: string): Frame
    local panel = Instance.new("Frame")
    panel.Name = "Stats"
    panel.Position = UDim2.fromOffset(24, 24)
    panel.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    panel.BackgroundTransparency = 0.08
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(90, 100, 140)
    stroke.Transparency = 0.25
    stroke.Parent = panel

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 16)
    padding.PaddingTop = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 16)
    padding.PaddingBottom = UDim.new(0, 12)
    padding.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = panel

    local titleLabel = newLabel(panel, 1, 18, Color3.fromRGB(230, 236, 255))
    titleLabel.Text = string.upper(title)

    return panel
end

local function newToast(parent: Instance, text: string, order: number): TextLabel
    local label = Instance.new("TextLabel")
    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    label.BackgroundTransparency = 0.2
    label.BorderSizePixel = 0
    label.TextColor3 = Color3.fromRGB(230, 236, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.LayoutOrder = order
    label.Size = UDim2.new(1, 0, 0, 34)
    label.Text = text
    label.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label

    return label
end

local function buildHud(spec: Panel.Spec): (ScreenGui, { [string]: TextLabel }, ScrollingFrame)
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "Feedback"
    gui.ResetOnSpawn = false
    -- Not ignored: the stats must not sit under the platform top bar, which is where they were
    -- unreadable.
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local panel = buildPanel(gui, spec.Title)
    panel.Size = UDim2.fromOffset(250, 40 + #spec.Rows * 26)

    local labels: { [string]: TextLabel } = {}
    for index, row in ipairs(spec.Rows) do
        local color = Color3.fromRGB(row.Color[1], row.Color[2], row.Color[3])
        local label = newLabel(panel, index + 1, row.Size, color)
        label.Text = `0 {row.Label}`
        labels[row.Id] = label
    end

    local stack = Instance.new("ScrollingFrame")
    stack.Name = "Toasts"
    stack.AnchorPoint = Vector2.new(0.5, 0)
    stack.Position = UDim2.new(0.5, 0, 0, 24)
    stack.Size = UDim2.fromOffset(360, 200)
    stack.BackgroundTransparency = 1
    stack.BorderSizePixel = 0
    stack.ScrollBarThickness = 0
    stack.CanvasSize = UDim2.new()
    stack.Parent = gui

    local stackLayout = Instance.new("UIListLayout")
    stackLayout.SortOrder = Enum.SortOrder.LayoutOrder
    stackLayout.Padding = UDim.new(0, 6)
    stackLayout.Parent = stack

    return gui, labels, stack
end

function Feedback.Init(ctx: any): any
    teardown()

    local settings = settingsFrom(ctx.Config)
    local spec = Panel.normalise({ Title = settings.Title, Rows = settings.Rows })
    local gui, labels, stack = buildHud(spec)

    local suffixes: { [string]: string } = {}
    for _, row in ipairs(spec.Rows) do
        suffixes[row.Id] = row.Label
    end

    state = {
        gui = gui,
        queue = Toasts.new(settings.Toasts),
        stack = stack,
        labels = labels,
        suffixes = suffixes,
        rendered = {},
        running = true,
    }

    return {
        notify = function(text: string)
            local current = state
            if current then
                current.queue:push(text)
            end
        end,
        setStat = function(id: string, value: number)
            local current = state
            if not current then
                return
            end
            local label = current.labels[id]
            local suffix = current.suffixes[id]
            if label and suffix then
                label.Text = `{Util.formatNumber(value)} {suffix}`
            end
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
                    label = newToast(current.stack, toast.text, index)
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
