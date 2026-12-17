--!strict
-- Gacha (client): renders the GACHA tab in Ui with visible odds and a themed reveal modal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)

local Gacha = { Id = "Gacha", Depends = { "Ui" } }
local DEFINITION = { Folder = "Gacha", Events = { "State", "Result" }, Functions = { "Roll" } }

local FONT_MAP: { [string]: Enum.Font } = {
    GothamBold = Enum.Font.GothamBold,
    FredokaOne = Enum.Font.FredokaOne,
    Merriweather = Enum.Font.Merriweather,
    Michroma = Enum.Font.Michroma,
}

local RARITY_COLORS: { [string]: { number } } = {
    Common = { 160, 170, 190 },
    Rare = { 80, 165, 255 },
    Epic = { 190, 95, 255 },
    Legendary = { 255, 195, 60 },
}

local function color3(channels: { number }): Color3
    return Color3.fromRGB(channels[1], channels[2], channels[3])
end

function Gacha.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local resultEvent = remotes.Result :: RemoteEvent
    local rollFunction = remotes.Roll :: RemoteFunction

    local state: any = nil
    local feedback: any = nil
    local modalGui: ScreenGui? = nil

    local function closeModal()
        if modalGui then
            modalGui:Destroy()
            modalGui = nil
        end
    end

    local function showRevealModal(result: any)
        closeModal()

        local player = Players.LocalPlayer
        local playerGui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
        if not playerGui then
            return
        end

        local item = if type(result.Item) == "table" then result.Item else {}
        local rarity = tostring(result.Rarity or item.Rarity or "Common")
        local rarityChannels = RARITY_COLORS[rarity] or theme.Accent
        local font = FONT_MAP[theme.Font] or Enum.Font.GothamBold
        local radius = if theme.Style == "Cyber" then 0 else theme.Corner

        local gui = Instance.new("ScreenGui")
        gui.Name = "GachaReveal"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 50
        gui.Parent = playerGui
        modalGui = gui

        local backdrop = Instance.new("TextButton")
        backdrop.Name = "Backdrop"
        backdrop.Size = UDim2.fromScale(1, 1)
        backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        backdrop.BackgroundTransparency = 0.45
        backdrop.BorderSizePixel = 0
        backdrop.Text = ""
        backdrop.AutoButtonColor = false
        backdrop.Parent = gui

        local card = Instance.new("Frame")
        card.Name = "Card"
        card.AnchorPoint = Vector2.new(0.5, 0.5)
        card.Position = UDim2.fromScale(0.5, 0.5)
        card.Size = UDim2.fromOffset(340, 230)
        card.BackgroundColor3 = color3(theme.Surface)
        card.BorderSizePixel = 0
        card.Parent = backdrop

        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, radius)
        cardCorner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = color3(rarityChannels)
        stroke.Thickness = math.max(2, theme.StrokeThickness)
        stroke.Parent = card

        local badge = Instance.new("TextLabel")
        badge.Name = "Rarity"
        badge.AnchorPoint = Vector2.new(0.5, 0)
        badge.Position = UDim2.fromScale(0.5, 0.08)
        badge.Size = UDim2.fromOffset(280, 28)
        badge.BackgroundTransparency = 1
        badge.Font = font
        badge.TextSize = theme.TextSize
        badge.TextColor3 = color3(rarityChannels)
        badge.Text = if result.IsPity then `{string.upper(rarity)} · PITY!` else string.upper(rarity)
        badge.Parent = card

        local title = Instance.new("TextLabel")
        title.Name = "ItemName"
        title.AnchorPoint = Vector2.new(0.5, 0)
        title.Position = UDim2.fromScale(0.5, 0.25)
        title.Size = UDim2.fromOffset(300, 36)
        title.BackgroundTransparency = 1
        title.Font = font
        title.TextSize = theme.TitleSize
        title.TextColor3 = color3(theme.Text)
        title.Text = tostring(item.Name or "Unknown Item")
        title.Parent = card

        local stats = if type(item.Stats) == "table" then item.Stats else {}
        local detail = Instance.new("TextLabel")
        detail.Name = "Detail"
        detail.AnchorPoint = Vector2.new(0.5, 0)
        detail.Position = UDim2.fromScale(0.5, 0.45)
        detail.Size = UDim2.fromOffset(300, 44)
        detail.BackgroundTransparency = 1
        detail.Font = font
        detail.TextSize = theme.TextSize - 2
        detail.TextColor3 = color3(theme.Muted)
        detail.Text =
            `{tostring(item.Slot or "Gear")} · ATK {stats.Attack or 0} · DEF {stats.Defense or 0} · SPD {stats.Speed or 0}`
        detail.TextWrapped = true
        detail.Parent = card

        local okButton = Instance.new("TextButton")
        okButton.Name = "Close"
        okButton.AnchorPoint = Vector2.new(0.5, 1)
        okButton.Position = UDim2.fromScale(0.5, 0.9)
        okButton.Size = UDim2.fromOffset(140, 40)
        okButton.BackgroundColor3 = color3(theme.Accent)
        okButton.BorderSizePixel = 0
        okButton.Font = font
        okButton.TextSize = theme.ButtonSize
        okButton.TextColor3 = color3(theme.Background)
        okButton.Text = "NICE!"
        okButton.Parent = card

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, radius)
        btnCorner.Parent = okButton

        okButton.Activated:Connect(closeModal)
        backdrop.Activated:Connect(closeModal)
    end

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        local cost = state.Cost or 50
        local pity = state.Pity or 0
        local threshold = state.PityThreshold or 10
        local pityRarity = state.PityRarity or "Epic"

        table.insert(list, {
            Id = "gacha_roll",
            Label = `ROLL ({cost} coins)`,
            Value = `Pity {pity}/{threshold} ({pityRarity}+)`,
            Action = "buy",
            Enabled = coins >= cost,
        })

        for _, entry in ipairs(state.Percentages or {}) do
            local pct = string.format("%.1f%%", entry.Percent or 0)
            table.insert(list, {
                Id = `odds_{string.lower(entry.Rarity)}`,
                Label = `{entry.Rarity} Odds`,
                Value = pct,
                Action = "none",
                Enabled = false,
            })
        end

        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("gacha", "GACHA", rows(), function(id: string)
            if id ~= "gacha_roll" then
                return
            end
            local ok, payload = rollFunction:InvokeServer()
            if not ok and type(payload) == "string" and feedback and type(feedback.notify) == "function" then
                feedback.notify(payload)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    resultEvent.OnClientEvent:Connect(function(result: any)
        if type(result) == "table" then
            showRevealModal(result)
        end
    end)

    return {
        render = render,
        closeModal = closeModal,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Gacha.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Gacha.Destroy(_ctx: any, api: any)
    if api and type(api.closeModal) == "function" then
        api.closeModal()
    end
end

return Gacha
