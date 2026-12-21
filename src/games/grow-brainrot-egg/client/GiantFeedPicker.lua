--!strict
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local Rules = require(shared.GiantEggRules)
local Mutations = require(shared.Mutations)
local Theme = require(script.Parent.UiTheme)
local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"

return function(gui: ScreenGui, remote: RemoteEvent)
    local state: any = {}
    game.ReplicatedStorage.GrowBrainrotRemotes.StateSync.OnClientEvent:Connect(function(s)
        state = s
    end)
    remote.OnClientEvent:Connect(function()
        if gui:FindFirstChild("ActionShield") then
            return
        end
        local shield = Instance.new("Frame")
        shield.Name, shield.Size, shield.BackgroundColor3 = "ActionShield", UDim2.fromScale(1, 1), Theme.BG_DARK
        shield.BackgroundTransparency, shield.ZIndex, shield.Parent = 0.3, 110, gui
        local card = Instance.new("Frame")
        card.Size, card.AnchorPoint, card.Position =
            UDim2.fromOffset(430, 340), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
        card.BackgroundColor3, card.ZIndex, card.Parent = Theme.BG_TOP, 111, shield
        Theme.corner(card, 18)
        Theme.stroke(card, Theme.BORDER)
        local title = Instance.new("TextLabel")
        title.Size, title.Position, title.BackgroundTransparency = UDim2.new(1, -24, 0, 40), UDim2.fromOffset(12, 4), 1
        title.Text, title.Font, title.TextSize, title.TextColor3, title.ZIndex =
            if es then "ALIMENTAR HUEVO" else "FEED EGG", Enum.Font.GothamBlack, 20, Theme.TEXT, 112
        title.Parent = card
        local selected, count = "normal", 1
        for _, mut in Mutations.list() do
            if ((state.essences or {})[mut.id] or 0) > 0 then
                selected = mut.id
                break
            end
        end
        local buttons: { [string]: TextButton } = {}
        local info = Instance.new("TextLabel")
        info.Size, info.Position, info.BackgroundTransparency = UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 192), 1
        info.TextColor3, info.Font, info.TextSize, info.ZIndex = Theme.TEXT, Enum.Font.GothamBold, 16, 112
        info.Parent = card
        local function available(): number
            return math.min(10000, (state.essences or {})[selected] or 0)
        end
        local function refresh()
            count = math.clamp(count, 0, available())
            for id, button in pairs(buttons) do
                button.BackgroundColor3 = if id == selected then Theme.GREEN else Theme.BG_DARK
                button.Text = id .. "  " .. tostring((state.essences or {})[id] or 0)
            end
            info.Text = tostring(count)
                .. "  •  +"
                .. tostring(Rules.energyOf(selected) * count)
                .. (if es then " energía" else " energy")
        end
        for i, mut in Mutations.list() do
            local b = Instance.new("TextButton")
            b.Size, b.Position =
                UDim2.fromOffset(130, 32), UDim2.fromOffset(12 + ((i - 1) % 3) * 136, 48 + math.floor((i - 1) / 3) * 38)
            b.TextColor3, b.Font, b.TextSize, b.ZIndex, b.Parent = Theme.TEXT, Enum.Font.GothamBold, 16, 112, card
            Theme.corner(b, 8)
            buttons[mut.id] = b
            b.Activated:Connect(function()
                selected, count = mut.id, 1
                refresh()
            end)
        end
        local function button(text: string, x: number, y: number, w: number, action: () -> ())
            local b = Instance.new("TextButton")
            b.Size, b.Position, b.Text, b.TextColor3 = UDim2.fromOffset(w, 38), UDim2.fromOffset(x, y), text, Theme.TEXT
            b.BackgroundColor3, b.Font, b.TextSize, b.ZIndex, b.Parent =
                Theme.BG_DARK, Enum.Font.GothamBold, 15, 112, card
            Theme.corner(b, 8)
            b.Activated:Connect(action)
        end
        button("−", 12, 234, 90, function()
            count -= 1
            refresh()
        end)
        button("+", 110, 234, 90, function()
            count += 1
            refresh()
        end)
        button(if es then "Máximo" else "Max", 208, 234, 210, function()
            count = available()
            refresh()
        end)
        button(if es then "Cancelar" else "Cancel", 12, 290, 196, function()
            shield:Destroy()
        end)
        button(if es then "Continuar" else "Continue", 218, 290, 200, function()
            if count > 0 then
                remote:FireServer(selected, count)
            elseif state.giantEgg and state.giantEgg.energy >= state.giantEgg.goal then
                remote:FireServer("reserve", 0)
            else
                return
            end
            shield:Destroy()
        end)
        refresh()
    end)
end
