--!strict
-- UI element builders for FlashSale banner.

local Theme = require(game:GetService("ReplicatedStorage").Framework.Capability.Ui.Theme)

local BannerStyle = {}

function BannerStyle.rgb(channels: { number }): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function BannerStyle.addCorner(parent: GuiObject, radius: number)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, math.max(2, radius))
    corner.Parent = parent
end

function BannerStyle.makeLabel(
    parent: GuiObject,
    name: string,
    pos: UDim2,
    size: UDim2,
    textSize: number,
    color: Color3
): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = name
    label.BackgroundTransparency = 1
    label.Position = pos
    label.Size = size
    label.Font = Enum.Font.GothamBold
    label.TextSize = textSize
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = color
    label.Text = ""
    label.Parent = parent
    return label
end

function BannerStyle.makeContainer(gui: ScreenGui, theme: Theme.Spec): Frame
    local container = Instance.new("Frame")
    container.Name = "BannerFrame"
    container.AnchorPoint = Vector2.new(1, 0)
    container.Position = UDim2.new(1, -16, 0, 76)
    container.Size = UDim2.fromOffset(308, 62)
    container.BackgroundColor3 = BannerStyle.rgb(theme.Background)
    container.BackgroundTransparency = 0.08
    container.BorderSizePixel = 0
    container.Visible = false
    container.Parent = gui
    BannerStyle.addCorner(container, math.max(4, theme.Corner))

    local stroke = Instance.new("UIStroke")
    stroke.Color = BannerStyle.rgb(theme.Accent)
    stroke.Thickness = math.max(1, theme.StrokeThickness)
    stroke.Parent = container
    return container
end

return BannerStyle
