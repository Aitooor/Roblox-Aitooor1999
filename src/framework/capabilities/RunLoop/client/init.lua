--!strict
-- RunLoop (client): themed Run Summary / Play Again modal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Summary = require(ReplicatedStorage.Framework.Capability.RunLoop.Summary)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local RunLoop = { Id = "RunLoop" }
local DEFINITION = { Folder = "RunLoop", Events = { "Ended", "Restart" }, Functions = {} }

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function createStatLabel(parent: Instance, theme: Theme.Spec, order: number): TextLabel
    local label = Instance.new("TextLabel")
    label.LayoutOrder = order
    label.Size = UDim2.fromOffset(372, 32)
    label.BackgroundColor3 = colour(theme.Surface)
    label.BorderSizePixel = 0
    label.Font = Enum.Font.GothamMedium
    label.TextSize = theme.TextSize
    label.TextColor3 = colour(theme.Text)
    label.Text = ""
    label.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, theme.Corner)
    corner.Parent = label

    return label
end

function RunLoop.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local endedEvent = remotes.Ended :: RemoteEvent
    local restartEvent = remotes.Restart :: RemoteEvent

    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "RunLoop"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local backdrop = Instance.new("Frame")
    backdrop.Name = "Backdrop"
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.5
    backdrop.BorderSizePixel = 0
    backdrop.Visible = false
    backdrop.Parent = gui

    local container = Instance.new("Frame")
    container.Name = "SummaryModal"
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Position = UDim2.fromScale(0.5, 0.5)
    container.Size = UDim2.fromOffset(420, 310)
    container.BackgroundColor3 = colour(theme.Background)
    container.BorderSizePixel = 0
    container.Parent = backdrop

    local containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius = UDim.new(0, theme.Corner + 4)
    containerCorner.Parent = container

    local containerStroke = Instance.new("UIStroke")
    containerStroke.Color = colour(theme.Accent)
    containerStroke.Thickness = 2
    containerStroke.Parent = container

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 18)
    padding.PaddingBottom = UDim.new(0, 18)
    padding.PaddingLeft = UDim.new(0, 24)
    padding.PaddingRight = UDim.new(0, 24)
    padding.Parent = container

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, theme.Spacing)
    layout.Parent = container

    local heading = Instance.new("TextLabel")
    heading.Name = "Heading"
    heading.LayoutOrder = 1
    heading.Size = UDim2.fromOffset(372, 36)
    heading.BackgroundTransparency = 1
    heading.Font = Enum.Font.GothamBold
    heading.TextSize = theme.TitleSize
    heading.TextColor3 = colour(theme.Accent)
    heading.Text = "RUN ENDED"
    heading.Parent = container

    local waveLabel = createStatLabel(container, theme, 2)
    local killsLabel = createStatLabel(container, theme, 3)
    local coinsLabel = createStatLabel(container, theme, 4)
    local durationLabel = createStatLabel(container, theme, 5)

    local playAgainButton = Instance.new("TextButton")
    playAgainButton.Name = "PlayAgain"
    playAgainButton.LayoutOrder = 6
    playAgainButton.Size = UDim2.fromOffset(220, theme.RowHeight)
    playAgainButton.BackgroundColor3 = colour(theme.Accent)
    playAgainButton.BorderSizePixel = 0
    playAgainButton.Font = Enum.Font.GothamBold
    playAgainButton.TextSize = theme.ButtonSize
    playAgainButton.TextColor3 = colour(theme.Background)
    playAgainButton.Text = "PLAY AGAIN"
    playAgainButton.Parent = container

    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, theme.Corner)
    buttonCorner.Parent = playAgainButton

    return {
        gui = gui,
        backdrop = backdrop,
        heading = heading,
        waveLabel = waveLabel,
        killsLabel = killsLabel,
        coinsLabel = coinsLabel,
        durationLabel = durationLabel,
        playAgainButton = playAgainButton,
        endedEvent = endedEvent,
        restartEvent = restartEvent,
    }
end

function RunLoop.Start(_ctx: any, api: any)
    api.endedEvent.OnClientEvent:Connect(function(payload: any)
        local formatted = Summary.format(payload)
        api.heading.Text = formatted.title
        api.waveLabel.Text = formatted.waveLine
        api.killsLabel.Text = formatted.killsLine
        api.coinsLabel.Text = formatted.coinsLine
        api.durationLabel.Text = formatted.durationLine
        api.backdrop.Visible = true
    end)

    api.playAgainButton.Activated:Connect(function()
        api.backdrop.Visible = false
        api.restartEvent:FireServer()
    end)
end

function RunLoop.Destroy(_ctx: any, api: any)
    api.gui:Destroy()
end

return RunLoop
