--!strict
-- Child widget builders for the Tutorial onboarding objective pill.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)

local PillWidgets = {}

function PillWidgets.createHeader(parent: Frame, theme: Theme.Spec): TextLabel
    local header = Instance.new("TextLabel")
    header.Name = "StepHeader"
    header.Size = UDim2.fromOffset(200, 20)
    header.Position = UDim2.fromOffset(0, 0)
    header.BackgroundTransparency = 1
    header.Font = Style.fontEnum(theme.Font)
    header.TextSize = 13
    header.TextColor3 = Style.colour(theme.Accent)
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.TextTruncate = Enum.TextTruncate.AtEnd
    header.Text = ""
    header.Parent = parent
    return header
end

function PillWidgets.createDescription(parent: Frame, theme: Theme.Spec): TextLabel
    local description = Instance.new("TextLabel")
    description.Name = "StepDescription"
    description.Size = UDim2.fromOffset(232, 26)
    description.Position = UDim2.fromOffset(0, 22)
    description.BackgroundTransparency = 1
    description.Font = Style.fontEnum(theme.Font)
    description.TextSize = 12
    description.TextColor3 = Style.colour(theme.Text)
    description.TextXAlignment = Enum.TextXAlignment.Left
    description.TextYAlignment = Enum.TextYAlignment.Top
    description.TextWrapped = true
    description.Text = ""
    description.Parent = parent
    return description
end

function PillWidgets.createDismissButton(parent: Frame, theme: Theme.Spec): TextButton
    local dismissBtn = Instance.new("TextButton")
    dismissBtn.Name = "DismissButton"
    dismissBtn.Size = UDim2.fromOffset(22, 22)
    dismissBtn.Position = UDim2.fromOffset(210, -2)
    dismissBtn.BackgroundColor3 = Style.colour(theme.Surface)
    dismissBtn.BorderSizePixel = 0
    dismissBtn.Font = Style.fontEnum(theme.Font)
    dismissBtn.TextSize = 12
    dismissBtn.TextColor3 = Style.colour(theme.Muted)
    dismissBtn.Text = "X"
    dismissBtn.Parent = parent

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = dismissBtn

    return dismissBtn
end

return PillWidgets
