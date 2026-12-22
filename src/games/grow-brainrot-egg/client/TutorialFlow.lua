--!strict
local ClientLocale = require(script.Parent.ClientLocale)
local Theme = require(script.Parent.UiTheme)
local player = game.Players.LocalPlayer
local TutorialFlow = {}
local token = 0
function TutorialFlow.notify(gui: ScreenGui, text: string)
    token += 1
    local id = token
    gui:SetAttribute("Notice", text)
    task.delay(2.4, function()
        if token == id then
            gui:SetAttribute("Notice", nil)
        end
    end)
end
function TutorialFlow.start(gui: ScreenGui)
    local hint = Instance.new("TextButton")
    hint.Name = "NextGoal"
    hint.AnchorPoint = Vector2.new(0.5, 1)
    hint.BackgroundColor3, hint.BackgroundTransparency = Theme.BG_DARK, 0.12
    hint.Text, hint.AutoButtonColor = "", false
    hint.Parent = gui
    local title = Instance.new("TextLabel")
    title.Size, title.Position = UDim2.new(1, -24, 0, 17), UDim2.fromOffset(12, 4)
    title.BackgroundTransparency, title.TextColor3 = 1, Theme.GOLD
    title.Font, title.TextSize, title.TextXAlignment = Enum.Font.GothamBold, 11, Enum.TextXAlignment.Left
    title.Parent = hint
    local body = Instance.new("TextLabel")
    body.Size, body.Position = UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 22)
    body.BackgroundTransparency, body.TextColor3 = 1, Theme.TEXT
    body.Font, body.TextSize, body.TextXAlignment = Enum.Font.GothamBold, 17, Enum.TextXAlignment.Left
    body.TextTruncate, body.Parent = Enum.TextTruncate.AtEnd, hint
    local journeyText = require(script.Parent.JourneyText)
    local remote = game.ReplicatedStorage.GrowBrainrotRemotes.HatchEgg
    hint.Activated:Connect(function()
        if player:GetAttribute("StarterEgg") and body.Text == journeyText("gift") then
            remote:FireServer("meteor_egg")
        end
    end)
    Theme.corner(hint, 18)
    Theme.stroke(hint, Theme.BORDER, 2)
    local function update()
        local spanish = ClientLocale.get() == "es"
        local gift = journeyText("gift")
        local notice = gui:GetAttribute("Notice")
        body.Text = notice or player:GetAttribute("JourneyHint") or ""
        hint.Visible = body.Text ~= "" and not gui:GetAttribute("HudHidden")
        local canHatch = body.Text == gift and player:GetAttribute("StarterEgg") == true
        local brief = gui:GetAttribute("CompactHud") == true and not notice and not canHatch
        hint.Size = if brief then UDim2.fromOffset(248, 32) else UDim2.fromOffset(340, 58)
        hint.Position = UDim2.new(0.5, 0, 1, if brief then -9 else -18)
        title.Visible = not brief
        body.Position = UDim2.fromOffset(12, if brief then 2 else 22)
        hint.Selectable, hint.AutoButtonColor = canHatch, canHatch
        title.Text = if notice
            then (if spanish then "AVISO" else "NOTICE")
            elseif canHatch then (if spanish then "OBJETIVO  •  PULSA PARA ABRIR" else "GOAL  •  TAP TO HATCH")
            else (if spanish then "OBJETIVO" else "GOAL")
        local distance = player:GetAttribute("JourneyDistance")
        if not notice and not canHatch and type(distance) == "number" then
            title.Text ..= "  •  " .. tostring(distance) .. " studs"
        end
        hint.BackgroundColor3 = if canHatch then Color3.fromRGB(21, 110, 82) else Theme.BG_DARK
    end
    gui:GetAttributeChangedSignal("HudHidden"):Connect(update)
    gui:GetAttributeChangedSignal("CompactHud"):Connect(update)
    gui:GetAttributeChangedSignal("Notice"):Connect(update)
    player:GetAttributeChangedSignal("JourneyHint"):Connect(update)
    player:GetAttributeChangedSignal("JourneyDistance"):Connect(update)
    ClientLocale.onChange(update)
    update()
    task.spawn(require(script.Parent.ArrivalView), gui)
end
return TutorialFlow
