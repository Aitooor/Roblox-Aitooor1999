--!strict
-- SkillDraft (client): themed 3-card roguelike draft modal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local SkillDraft = { Id = "SkillDraft" }
local DEFINITION = { Folder = "SkillDraft", Events = { "Offer", "Pick" }, Functions = {} }

local RARITY_COLORS: { [string]: Color3 } = {
    Common = Color3.fromRGB(148, 160, 190),
    Rare = Color3.fromRGB(82, 204, 255),
    Epic = Color3.fromRGB(255, 196, 68),
}

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local KEY_TO_INDEX: { [Enum.KeyCode]: number } = {
    [Enum.KeyCode.One] = 1,
    [Enum.KeyCode.Two] = 2,
    [Enum.KeyCode.Three] = 3,
}

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

local function fontEnum(name: Theme.FontName): Enum.Font
    return FONT_MAP[name] or Enum.Font.GothamBold
end

local function cornerRadius(theme: Theme.Spec, offset: number?): UDim
    if theme.Style == "Cyber" then
        return UDim.new(0, 0)
    end
    return UDim.new(0, math.max(0, theme.Corner + (offset or 0)))
end

function SkillDraft.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local offerEvent = remotes.Offer :: RemoteEvent
    local pickEvent = remotes.Pick :: RemoteEvent

    local player = Players.LocalPlayer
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
    container.BackgroundColor3 = colour(theme.Background)
    container.BorderSizePixel = 0
    container.Parent = backdrop

    local containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius = cornerRadius(theme, 4)
    containerCorner.Parent = container

    local containerStroke = Instance.new("UIStroke")
    containerStroke.Color = colour(theme.Accent)
    containerStroke.Thickness = math.max(1, theme.StrokeThickness)
    containerStroke.Parent = container

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, 0, 0, 42)
    heading.BackgroundTransparency = 1
    heading.Font = fontEnum(theme.Font)
    heading.TextSize = 20
    heading.TextColor3 = colour(theme.Text)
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
        offerEvent = offerEvent,
        pickEvent = pickEvent,
    }
end

function SkillDraft.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    local theme: Theme.Spec = api.theme

    local currentCards: { any } = {}

    local function clearCards()
        for _, child in ipairs(api.row:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end
    end

    local function pickCard(card: any)
        if not api.backdrop.Visible then
            return
        end
        api.backdrop.Visible = false
        currentCards = {}
        api.pickEvent:FireServer(card.Id)
        if feedback then
            feedback.notify(`Picked {card.Title}!`)
        end
    end

    api.inputConn = UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
        if gameProcessed or not api.backdrop.Visible then
            return
        end
        local index = KEY_TO_INDEX[input.KeyCode]
        if index and currentCards[index] then
            pickCard(currentCards[index])
        end
    end)

    api.offerEvent.OnClientEvent:Connect(function(cards: { any })
        clearCards()
        currentCards = cards
        local font = fontEnum(theme.Font)
        for index, card in ipairs(cards) do
            local rarityKey = tostring(card.Rarity)
            local rarityColor = RARITY_COLORS[rarityKey] or colour(theme.Accent)

            local btn = Instance.new("TextButton")
            btn.Name = card.Id
            btn.Size = UDim2.fromOffset(186, 198)
            btn.BackgroundColor3 = colour(theme.Surface)
            btn.BorderSizePixel = 0
            btn.Text = ""
            btn.AutoButtonColor = true
            btn.Parent = api.row

            local corner = Instance.new("UICorner")
            corner.CornerRadius = cornerRadius(theme, 0)
            corner.Parent = btn

            local cardGrad = Instance.new("UIGradient")
            cardGrad.Rotation = 90
            cardGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(215, 215, 224)),
            })
            cardGrad.Parent = btn

            local stroke = Instance.new("UIStroke")
            stroke.Color = rarityColor
            stroke.Thickness = math.max(1, theme.StrokeThickness)
            stroke.Parent = btn

            local badge = Instance.new("Frame")
            badge.Name = "RarityBadge"
            badge.AnchorPoint = Vector2.new(0.5, 0)
            badge.Position = UDim2.new(0.5, 0, 0, 12)
            badge.Size = UDim2.fromOffset(112, 24)
            badge.BackgroundColor3 = rarityColor
            badge.BackgroundTransparency = 0.82
            badge.BorderSizePixel = 0
            badge.Parent = btn

            local badgeCorner = Instance.new("UICorner")
            badgeCorner.CornerRadius = cornerRadius(theme, -4)
            badgeCorner.Parent = badge

            local badgeStroke = Instance.new("UIStroke")
            badgeStroke.Color = rarityColor
            badgeStroke.Thickness = 1
            badgeStroke.Transparency = 0.35
            badgeStroke.Parent = badge

            local rarity = Instance.new("TextLabel")
            rarity.Size = UDim2.fromScale(1, 1)
            rarity.BackgroundTransparency = 1
            rarity.Font = font
            rarity.TextSize = 12
            rarity.TextColor3 = rarityColor
            rarity.Text = string.upper(rarityKey)
            rarity.Parent = badge

            local title = Instance.new("TextLabel")
            title.Position = UDim2.fromOffset(10, 44)
            title.Size = UDim2.new(1, -20, 0, 40)
            title.BackgroundTransparency = 1
            title.Font = font
            title.TextSize = 17
            title.TextColor3 = colour(theme.Text)
            title.TextWrapped = true
            title.Text = tostring(card.Title)
            title.Parent = btn

            local divider = Instance.new("Frame")
            divider.Name = "Divider"
            divider.Position = UDim2.fromOffset(20, 90)
            divider.Size = UDim2.new(1, -40, 0, 1)
            divider.BackgroundColor3 = rarityColor
            divider.BackgroundTransparency = 0.65
            divider.BorderSizePixel = 0
            divider.Parent = btn

            local desc = Instance.new("TextLabel")
            desc.Position = UDim2.fromOffset(12, 98)
            desc.Size = UDim2.new(1, -24, 0, 72)
            desc.BackgroundTransparency = 1
            desc.Font = font
            desc.TextSize = 14
            desc.TextColor3 = colour(theme.Muted)
            desc.TextWrapped = true
            desc.Text = tostring(card.Description)
            desc.Parent = btn

            local pickHint = Instance.new("TextLabel")
            pickHint.Position = UDim2.new(0, 10, 1, -22)
            pickHint.Size = UDim2.new(1, -20, 0, 16)
            pickHint.BackgroundTransparency = 1
            pickHint.Font = font
            pickHint.TextSize = 11
            pickHint.TextColor3 = rarityColor
            pickHint.Text = if index <= 3 then `[{index}] SELECT` else "SELECT"
            pickHint.Parent = btn

            btn.Activated:Connect(function()
                pickCard(card)
            end)
        end
        api.backdrop.Visible = true
    end)
end

function SkillDraft.Destroy(_ctx: any, api: any)
    if api.inputConn then
        api.inputConn:Disconnect()
        api.inputConn = nil
    end
    api.gui:Destroy()
end

return SkillDraft
