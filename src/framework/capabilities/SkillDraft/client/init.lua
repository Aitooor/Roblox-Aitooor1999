--!strict
-- SkillDraft (client): themed 3-card roguelike draft modal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local SkillDraft = { Id = "SkillDraft" }
local DEFINITION = { Folder = "SkillDraft", Events = { "Offer", "Pick" }, Functions = {} }

local RARITY_COLORS: { [string]: Color3 } = {
    Common = Color3.fromRGB(148, 160, 190),
    Rare = Color3.fromRGB(82, 204, 255),
    Epic = Color3.fromRGB(255, 196, 68),
}

local function colour(channels: Theme.Channel): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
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
    containerCorner.CornerRadius = UDim.new(0, theme.Corner + 4)
    containerCorner.Parent = container

    local containerStroke = Instance.new("UIStroke")
    containerStroke.Color = colour(theme.Accent)
    containerStroke.Thickness = 2
    containerStroke.Parent = container

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, 0, 0, 42)
    heading.BackgroundTransparency = 1
    heading.Font = Enum.Font.GothamBold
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

    local function clearCards()
        for _, child in ipairs(api.row:GetChildren()) do
            if child:IsA("GuiObject") then
                child:Destroy()
            end
        end
    end

    api.offerEvent.OnClientEvent:Connect(function(cards: { any })
        clearCards()
        for _, card in ipairs(cards) do
            local btn = Instance.new("TextButton")
            btn.Name = card.Id
            btn.Size = UDim2.fromOffset(186, 198)
            btn.BackgroundColor3 = colour(theme.Surface)
            btn.BorderSizePixel = 0
            btn.Text = ""
            btn.AutoButtonColor = true
            btn.Parent = api.row

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, theme.Corner)
            corner.Parent = btn

            local stroke = Instance.new("UIStroke")
            stroke.Color = RARITY_COLORS[card.Rarity] or colour(theme.Accent)
            stroke.Thickness = 2
            stroke.Parent = btn

            local rarity = Instance.new("TextLabel")
            rarity.Position = UDim2.fromOffset(10, 14)
            rarity.Size = UDim2.new(1, -20, 0, 20)
            rarity.BackgroundTransparency = 1
            rarity.Font = Enum.Font.GothamBold
            rarity.TextSize = 13
            rarity.TextColor3 = RARITY_COLORS[card.Rarity] or colour(theme.Accent)
            rarity.Text = string.upper(tostring(card.Rarity))
            rarity.Parent = btn

            local title = Instance.new("TextLabel")
            title.Position = UDim2.fromOffset(10, 48)
            title.Size = UDim2.new(1, -20, 0, 32)
            title.BackgroundTransparency = 1
            title.Font = Enum.Font.GothamBold
            title.TextSize = 18
            title.TextColor3 = colour(theme.Text)
            title.TextWrapped = true
            title.Text = tostring(card.Title)
            title.Parent = btn

            local desc = Instance.new("TextLabel")
            desc.Position = UDim2.fromOffset(10, 96)
            desc.Size = UDim2.new(1, -20, 0, 64)
            desc.BackgroundTransparency = 1
            desc.Font = Enum.Font.Gotham
            desc.TextSize = 15
            desc.TextColor3 = colour(theme.Muted)
            desc.TextWrapped = true
            desc.Text = tostring(card.Description)
            desc.Parent = btn

            btn.Activated:Connect(function()
                api.backdrop.Visible = false
                api.pickEvent:FireServer(card.Id)
                if feedback then
                    feedback.notify(`Picked {card.Title}!`)
                end
            end)
        end
        api.backdrop.Visible = true
    end)
end

function SkillDraft.Destroy(_ctx: any, api: any)
    api.gui:Destroy()
end

return SkillDraft
