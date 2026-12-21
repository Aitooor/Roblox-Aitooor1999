--!strict
-- CardItemView: builds a single rarity-styled card for CardGrid.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KitTheme = require(ReplicatedStorage.Framework.Capability.Ui.KitTheme)

local CardItemView = {}

export type CardItem = {
    id: string,
    title: string,
    subtitle: string?,
    badge: string?,
    rarity: string?,
    actionLabel: string,
    actionColor: Color3?,
    disabled: boolean?,
    onAction: () -> (),
}

local function round(parent: Instance, r: UDim)
    local c = Instance.new("UICorner")
    c.CornerRadius = r
    c.Parent = parent
end

local function label(parent: Instance, text: string, pos: UDim2, size: UDim2, textSize: number, color: Color3)
    local l = Instance.new("TextLabel")
    l.Position = pos
    l.Size = size
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamBlack
    l.TextSize = textSize
    l.TextWrapped = true
    l.TextColor3 = color
    l.Text = text
    l.ZIndex = 44
    l.Parent = parent
    return l
end

function CardItemView.build(parent: Instance, idx: number, item: CardItem): (Frame, TextButton)
    local accent = KitTheme.rarityColor(item.rarity)
    local card = Instance.new("Frame")
    card.Name = `Card_{item.id}`
    card.LayoutOrder = idx
    card.BackgroundColor3 = KitTheme.Colors.CardBg
    card.BorderSizePixel = 0
    card.ZIndex = 43
    card.Parent = parent
    round(card, UDim.new(0, 14))

    local stroke = Instance.new("UIStroke")
    stroke.Color = accent
    stroke.Thickness = 2.5
    stroke.Parent = card

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, 0, 0, 6)
    bar.BackgroundColor3 = accent
    bar.BorderSizePixel = 0
    bar.ZIndex = 44
    bar.Parent = card

    label(card, item.title, UDim2.fromOffset(8, 14), UDim2.new(1, -16, 0, 38), 15, KitTheme.Colors.TextPrimary)
    if item.subtitle then
        label(card, item.subtitle, UDim2.fromOffset(8, 54), UDim2.new(1, -16, 0, 34), 12, KitTheme.Colors.TextMuted)
    end
    if item.badge then
        local b =
            label(card, item.badge, UDim2.new(0.5, 0, 0, 94), UDim2.fromOffset(118, 22), 11, Color3.fromRGB(16, 14, 34))
        b.AnchorPoint = Vector2.new(0.5, 0)
        b.BackgroundTransparency = 0
        b.BackgroundColor3 = accent
        round(b, UDim.new(1, 0))
    end

    local btn = Instance.new("TextButton")
    btn.AnchorPoint = Vector2.new(0.5, 1)
    btn.Position = UDim2.new(0.5, 0, 1, -10)
    btn.Size = UDim2.new(1, -18, 0, 34)
    btn.BackgroundColor3 = item.actionColor or accent
    btn.Font = Enum.Font.GothamBlack
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(18, 16, 36)
    btn.Text = item.actionLabel
    btn.AutoButtonColor = not item.disabled
    btn.ZIndex = 44
    btn.Parent = card
    round(btn, UDim.new(0, 10))
    if not item.disabled then
        btn.Activated:Connect(item.onAction)
    end
    return card, btn
end

return CardItemView
