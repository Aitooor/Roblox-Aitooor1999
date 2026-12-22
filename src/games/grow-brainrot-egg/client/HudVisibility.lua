--!strict
local player = game.Players.LocalPlayer
local prompts = game:GetService("ProximityPromptService")
local Theme = require(script.Parent.UiTheme)

return function(gui: ScreenGui)
    local hp = Instance.new("Frame")
    hp.Name, hp.Size = "PlayerHealth", UDim2.fromOffset(152, 24)
    hp.AnchorPoint, hp.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 108)
    hp.BackgroundColor3 = Theme.BG_DARK
    hp.Visible, hp.ClipsDescendants, hp.Parent = false, true, gui
    Theme.corner(hp, 12)
    Theme.stroke(hp, Theme.BORDER, 2)
    local fill = Instance.new("Frame")
    fill.BackgroundColor3, fill.Parent = Theme.GREEN, hp
    Theme.corner(fill, 12)
    local number = Instance.new("TextLabel")
    number.Size, number.BackgroundTransparency = UDim2.fromScale(1, 1), 1
    number.Font, number.TextColor3, number.TextSize = Enum.Font.GothamBlack, Theme.TEXT, 16
    number.TextStrokeTransparency, number.Parent = 0.35, hp
    require(script.Parent.TopHudLayout)(gui)
    local hideTouch = require(script.Parent.ModalTouch)(player.PlayerGui)
    local emotes = gui.Parent:FindFirstChild("EmotesGui")
    local emotesButton = if emotes then emotes:FindFirstChild("EmotesHudButton") :: GuiObject? else nil
    local function show(name: string, visible: boolean)
        local node = gui:FindFirstChild(name)
        if node and node:IsA("GuiObject") then
            node.Visible = visible
        end
    end
    local function update()
        local overlay = gui:FindFirstChild("HatchCinematicOverlay") or gui:FindFirstChild("ActionShield")
        local emotesOpen = emotes ~= nil
            and (emotes:GetAttribute("WheelOpen") == true or emotes:GetAttribute("CatalogOpen") == true)
        local hidden = overlay ~= nil or gui:GetAttribute("PanelOpen") == true or emotesOpen
        if emotesButton then
            emotesButton.Visible = not hidden
        end
        gui:SetAttribute("HudHidden", hidden)
        hideTouch(hidden)
        prompts.Enabled = not hidden
        for _, id in { "CurrencyStrip", "QuickActions", "MusicToggle", "EggTabs" } do
            show(id, not hidden)
        end
        local char = player.Character
        local h = char and char:FindFirstChildOfClass("Humanoid")
        local fighting = char
            and char.PrimaryPart
            and char.PrimaryPart.Position.Z < -265
            and gui:GetAttribute("BossActive")
        show("ComboMeter", not hidden and gui:GetAttribute("ShowCombo") == true)
        show("StatusBanner", not hidden and not fighting)
        show("BossBar", not hidden and fighting == true)
        hp.Visible = not hidden and h ~= nil
        if hp.Visible and h then
            local fraction = math.clamp(h.Health / math.max(1, h.MaxHealth), 0, 1)
            fill.Size = UDim2.fromScale(fraction, 1)
            fill.BackgroundColor3 = if fraction < 0.3 then Theme.CLOSE_RED else Theme.GREEN
            number.Text = string.format("♥ %d / %d", math.ceil(h.Health), math.ceil(h.MaxHealth))
        end
    end
    for _, attribute in { "PanelOpen", "BossActive", "ShowCombo" } do
        gui:GetAttributeChangedSignal(attribute):Connect(update)
    end
    gui.ChildAdded:Connect(update)
    gui.ChildRemoved:Connect(update)
    if emotes then
        emotes:GetAttributeChangedSignal("WheelOpen"):Connect(update)
        emotes:GetAttributeChangedSignal("CatalogOpen"):Connect(update)
    end
    local function bind(char: Model)
        local h = char:WaitForChild("Humanoid", 8)
        if h and h:IsA("Humanoid") then
            h.HealthChanged:Connect(update)
        end
        update()
    end
    player.CharacterAdded:Connect(bind)
    if player.Character then
        task.spawn(bind, player.Character)
    end
    game.ReplicatedStorage.GrowBrainrotRemotes.StateSync.OnClientEvent:Connect(update)
    update()
end
