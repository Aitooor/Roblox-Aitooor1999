--!strict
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
    hint.Size, hint.Position = UDim2.fromOffset(420, 46), UDim2.new(0.5, -210, 1, -64)
    hint.BackgroundColor3, hint.BackgroundTransparency = Theme.BG_DARK, 0.12
    hint.TextColor3, hint.Font, hint.TextScaled = Theme.TEXT, Enum.Font.GothamBold, true
    hint.Parent = gui
    local gift = require(script.Parent.JourneyText)("gift")
    local remote = game.ReplicatedStorage.GrowBrainrotRemotes.HatchEgg
    hint.Activated:Connect(function()
        if player:GetAttribute("StarterEgg") and hint.Text == gift then
            remote:FireServer("meteor_egg")
        end
    end)
    Theme.corner(hint, 18)
    Theme.stroke(hint, Theme.BORDER, 2)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
    pad.PaddingTop, pad.PaddingBottom, pad.Parent = UDim.new(0, 5), UDim.new(0, 5), hint
    local function update()
        hint.Text = gui:GetAttribute("Notice") or player:GetAttribute("JourneyHint") or ""
        hint.Visible = hint.Text ~= "" and not gui:GetAttribute("HudHidden")
        hint.Selectable, hint.AutoButtonColor = hint.Text == gift, hint.Text == gift
        hint.BackgroundColor3 = if hint.Text == gift then Color3.fromRGB(21, 155, 105) else Theme.BG_DARK
    end
    gui:GetAttributeChangedSignal("HudHidden"):Connect(update)
    gui:GetAttributeChangedSignal("Notice"):Connect(update)
    player:GetAttributeChangedSignal("JourneyHint"):Connect(update)
    update()
    task.spawn(require(script.Parent.ArrivalView), gui)
end
return TutorialFlow
