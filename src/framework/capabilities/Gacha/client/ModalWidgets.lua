--!strict
-- UI widget builders for the Gacha reveal modal.

local Constants = require(script.Parent.Constants)

local ModalWidgets = {}

function ModalWidgets.createCorner(parent: Instance, radius: number)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
end

function ModalWidgets.createBackdrop(parent: Instance): TextButton
    local backdrop = Instance.new("TextButton")
    backdrop.Name = "Backdrop"
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 0.45
    backdrop.BorderSizePixel = 0
    backdrop.Text = ""
    backdrop.AutoButtonColor = false
    backdrop.Parent = parent
    return backdrop
end

function ModalWidgets.createCard(parent: Instance, theme: any, rarityChannels: { number }, radius: number): Frame
    local card = Instance.new("Frame")
    card.Name = "Card"
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.fromScale(0.5, 0.5)
    card.Size = UDim2.fromOffset(340, 230)
    card.BackgroundColor3 = Constants.color3(theme.Surface)
    card.BorderSizePixel = 0
    card.Parent = parent

    ModalWidgets.createCorner(card, radius)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Constants.color3(rarityChannels)
    stroke.Thickness = math.max(2, theme.StrokeThickness)
    stroke.Parent = card

    return card
end

function ModalWidgets.createLabel(
    parent: Instance,
    name: string,
    pos: UDim2,
    size: UDim2,
    font: Enum.Font,
    textSize: number,
    color: Color3,
    text: string
): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = name
    label.AnchorPoint = Vector2.new(0.5, 0)
    label.Position = pos
    label.Size = size
    label.BackgroundTransparency = 1
    label.Font = font
    label.TextSize = textSize
    label.TextColor3 = color
    label.Text = text
    label.Parent = parent
    return label
end

function ModalWidgets.createCloseButton(parent: Instance, font: Enum.Font, theme: any, radius: number): TextButton
    local button = Instance.new("TextButton")
    button.Name = "Close"
    button.AnchorPoint = Vector2.new(0.5, 1)
    button.Position = UDim2.fromScale(0.5, 0.9)
    button.Size = UDim2.fromOffset(140, 40)
    button.BackgroundColor3 = Constants.color3(theme.Accent)
    button.BorderSizePixel = 0
    button.Font = font
    button.TextSize = theme.ButtonSize
    button.TextColor3 = Constants.color3(theme.Background)
    button.Text = "NICE!"
    button.Parent = parent

    ModalWidgets.createCorner(button, radius)
    return button
end

return ModalWidgets
