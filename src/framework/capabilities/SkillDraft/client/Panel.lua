--!strict
-- Builds the draft window: backdrop, container, heading and the card row.

local Theme = require(game:GetService("ReplicatedStorage").Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)

local Panel = {}

export type Built = {
    theme: Theme.Spec,
    gui: ScreenGui,
    backdrop: Frame,
    row: Frame,
}

function Panel.build(player: Player, theme: Theme.Spec): Built
    local gui = Instance.new("ScreenGui")
    gui.Name = "SkillDraft"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.5
    backdrop.BorderSizePixel = 0
    backdrop.Visible = false
    backdrop.Parent = gui

    local container = Instance.new("Frame")
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Position = UDim2.fromScale(0.5, 0.5)
    container.Size = UDim2.fromOffset(620, 270)
    container.BackgroundColor3 = Style.colour(theme.Background)
    container.BorderSizePixel = 0
    container.Parent = backdrop

    local containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius = Style.cornerRadius(theme, 4)
    containerCorner.Parent = container

    local containerStroke = Instance.new("UIStroke")
    containerStroke.Color = Style.colour(theme.Accent)
    containerStroke.Thickness = math.max(1, theme.StrokeThickness)
    containerStroke.Parent = container

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, 0, 0, 42)
    heading.BackgroundTransparency = 1
    heading.Font = Style.font(theme.Font)
    heading.TextSize = 20
    heading.TextColor3 = Style.colour(theme.Text)
    heading.Text = "CHOOSE A SKILL"
    heading.Parent = container

    local row = Instance.new("Frame")
    row.Position = UDim2.fromOffset(16, 48)
    row.Size = UDim2.new(1, -32, 1, -64)
    row.BackgroundTransparency = 1
    row.Parent = container

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding = UDim.new(0, 12)
    layout.Parent = row

    return {
        theme = theme,
        gui = gui,
        backdrop = backdrop,
        row = row,
    }
end

return Panel
