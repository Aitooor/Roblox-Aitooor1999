--!strict
-- RunLoop (client): constructs the Run Summary / Play Again modal hierarchy.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Widgets = require(script.Parent.Widgets)

local ModalView = {}

export type ViewRefs = {
    gui: ScreenGui,
    backdrop: Frame,
    heading: TextLabel,
    waveLabel: TextLabel,
    killsLabel: TextLabel,
    coinsLabel: TextLabel,
    durationLabel: TextLabel,
    playAgainButton: TextButton,
}

local function createContainer(backdrop: Frame, theme: Theme.Spec): Frame
    local container = Instance.new("Frame")
    container.Name = "SummaryModal"
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Position = UDim2.fromScale(0.5, 0.5)
    container.Size = UDim2.fromOffset(420, 310)
    container.BackgroundColor3 = Widgets.colour(theme.Background)
    container.BorderSizePixel = 0
    container.Parent = backdrop

    Widgets.addCorner(container, theme.Corner + 4)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Widgets.colour(theme.Accent)
    stroke.Thickness = 2
    stroke.Parent = container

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

    return container
end

function ModalView.build(theme: Theme.Spec, playerGui: Instance): ViewRefs
    local gui = Instance.new("ScreenGui")
    gui.Name = "RunLoop"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = playerGui

    local backdrop = Instance.new("Frame")
    backdrop.Name = "Backdrop"
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.5
    backdrop.BorderSizePixel = 0
    backdrop.Visible = false
    backdrop.Parent = gui

    local container = createContainer(backdrop, theme)

    return {
        gui = gui,
        backdrop = backdrop,
        heading = Widgets.createHeading(container, theme),
        waveLabel = Widgets.createStatLabel(container, theme, 2),
        killsLabel = Widgets.createStatLabel(container, theme, 3),
        coinsLabel = Widgets.createStatLabel(container, theme, 4),
        durationLabel = Widgets.createStatLabel(container, theme, 5),
        playAgainButton = Widgets.createPlayAgainButton(container, theme),
    }
end

return ModalView
