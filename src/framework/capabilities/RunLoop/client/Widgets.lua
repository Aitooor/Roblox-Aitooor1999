--!strict
-- RunLoop (client): reusable UI widget builders for the summary modal.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Widgets = {}

function Widgets.colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function Widgets.addCorner(parent: Instance, radius: number): UICorner
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    return corner
end

function Widgets.createHeading(parent: Instance, theme: Theme.Spec): TextLabel
    local heading = Instance.new("TextLabel")
    heading.Name = "Heading"
    heading.LayoutOrder = 1
    heading.Size = UDim2.fromOffset(372, 36)
    heading.BackgroundTransparency = 1
    heading.Font = Enum.Font.GothamBold
    heading.TextSize = theme.TitleSize
    heading.TextColor3 = Widgets.colour(theme.Accent)
    heading.Text = "RUN ENDED"
    heading.Parent = parent
    return heading
end

function Widgets.createStatLabel(parent: Instance, theme: Theme.Spec, order: number): TextLabel
    local label = Instance.new("TextLabel")
    label.LayoutOrder = order
    label.Size = UDim2.fromOffset(372, 32)
    label.BackgroundColor3 = Widgets.colour(theme.Surface)
    label.BorderSizePixel = 0
    label.Font = Enum.Font.GothamMedium
    label.TextSize = theme.TextSize
    label.TextColor3 = Widgets.colour(theme.Text)
    label.Text = ""
    label.Parent = parent

    Widgets.addCorner(label, theme.Corner)
    return label
end

function Widgets.createPlayAgainButton(parent: Instance, theme: Theme.Spec): TextButton
    local button = Instance.new("TextButton")
    button.Name = "PlayAgain"
    button.LayoutOrder = 6
    button.Size = UDim2.fromOffset(220, theme.RowHeight)
    button.BackgroundColor3 = Widgets.colour(theme.Accent)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextSize = theme.ButtonSize
    button.TextColor3 = Widgets.colour(theme.Background)
    button.Text = "PLAY AGAIN"
    button.Parent = parent

    Widgets.addCorner(button, theme.Corner)
    return button
end

return Widgets
