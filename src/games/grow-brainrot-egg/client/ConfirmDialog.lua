--!strict
local Gui = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Theme = require(script.Parent.UiTheme)
local shared = game.ReplicatedStorage.Games.GrowBrainrotEgg
local pack = require(shared.LocalePack)
local locale = game:GetService("LocalizationService").RobloxLocaleId
local es = locale:sub(1, 2) == "es"

local function describe(d: any): string
    if d.kind == "sell" then
        return string.format(
            if es then "Vender %d mascotas\n+%d monedas\n−%d CPS" else "Sell %d pets\n+%d coins\n−%d CPS",
            d.count,
            d.payout,
            d.loss
        )
    elseif d.kind == "feed" then
        return string.format(
            if es then "Alimentar huevo\n%s ×%d\n+%d energía" else "Feed egg\n%s ×%d\n+%d energy",
            d.name,
            d.count,
            d.energy
        )
    end
    if d.kind == "rebirth" then
        local taskName = require(script.Parent.JourneyText)(d.challenge)
        local goal = (if d.ready then "✓ " else "• ") .. taskName
        local pets = if es then "Conservas" else "Pets kept"
        local damage = if es then "Daño" else "Pet damage"
        return string.format(
            "%s  R%d    •    %d $\n%s\n%s: %d    •    +1 💎\n%s → 75 $\n×%g CPS    •    %s ×%g",
            if es then "Renacer" else "Rebirth",
            d.level,
            d.cost,
            goal,
            pets,
            d.count,
            d.balance,
            d.factor,
            damage,
            d.damage
        )
    end
    local name = if d.kind == "egg" then pack.t(locale, d.name) .. " ×" .. d.count else d.name
    local bonus = if d.kind == "zone" then (if es then "Gratis en R" else "Free at R") .. d.level else ""
    return string.format("%s\n%d $\n%d → %d\n%s", name, d.cost, d.balance, math.max(0, d.balance - d.cost), bonus)
end

return function(gui: ScreenGui, remote: RemoteEvent)
    local close: ((boolean) -> ())? = nil
    Input.InputBegan:Connect(function(i)
        if close and (i.KeyCode == Enum.KeyCode.ButtonB or i.KeyCode == Enum.KeyCode.Escape) then
            close(false)
        end
    end)
    remote.OnClientEvent:Connect(function(id: string, d: any)
        if close then
            close(false)
        end
        local prev = Gui.SelectedObject
        local shield = Instance.new("TextButton")
        shield.Name, shield.Text, shield.Selectable = "ActionShield", "", false
        shield.Size, shield.BackgroundColor3, shield.BackgroundTransparency = UDim2.fromScale(1, 1), Theme.BG_DARK, 0.28
        shield.ZIndex, shield.Parent = 120, gui
        local card = Instance.new("Frame")
        card.Size, card.Position = UDim2.fromOffset(470, 308), UDim2.new(0.5, -235, 0.5, -154)
        card.BackgroundColor3, card.ZIndex, card.Parent = Theme.BG_TOP, 121, shield
        Theme.corner(card, 24)
        Theme.stroke(card, Theme.BORDER, 3)
        local label = Instance.new("TextLabel")
        label.Size, label.Position = UDim2.new(1, -32, 0, 203), UDim2.fromOffset(16, 12)
        label.Text, label.TextColor3, label.TextScaled = describe(d), Theme.TEXT, true
        label.Font, label.BackgroundTransparency, label.ZIndex, label.Parent = Enum.Font.GothamBold, 1, 122, card
        local size = UDim2.fromOffset(204, 58)
        local cancel =
            Theme.pillButton(card, if es then "Volver" else "Back", Theme.CLOSE_RED, UDim2.fromOffset(20, 228), size)
        local enabled = d.balance >= d.cost and d.ready ~= false
        local ok = Theme.pillButton(
            card,
            if enabled then (if es then "Confirmar" else "Confirm") else "🔒",
            if enabled then Theme.GREEN else Theme.BG_DARK,
            UDim2.fromOffset(246, 228),
            size
        )
        ok.ZIndex, cancel.ZIndex, ok.Selectable = 122, 122, enabled
        card.SelectionGroup = true
        local function finish(accept: boolean)
            if not shield.Parent then
                return
            end
            close = nil
            Gui.SelectedObject = if prev and prev:IsDescendantOf(gui) then prev else nil
            shield:Destroy()
            remote:FireServer(id, accept)
        end
        close = finish
        cancel.Activated:Connect(function()
            finish(false)
        end)
        if enabled then
            ok.Activated:Connect(function()
                finish(true)
            end)
        end
        if Input.PreferredInput == Enum.PreferredInput.Gamepad then
            Gui.SelectedObject = cancel
        end
        task.delay(19, function()
            finish(false)
        end)
    end)
end
