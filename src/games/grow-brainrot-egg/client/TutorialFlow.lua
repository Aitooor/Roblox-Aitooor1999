--!strict
local Theme = require(script.Parent.UiTheme)
local player = game.Players.LocalPlayer
local TutorialFlow = {}
function TutorialFlow.start(gui: ScreenGui)
    local hint = Instance.new("TextLabel")
    hint.Name = "NextGoal"
    hint.Size, hint.Position = UDim2.fromOffset(390, 36), UDim2.new(0.5, -195, 1, -112)
    hint.BackgroundColor3, hint.BackgroundTransparency = Theme.BG_DARK, 0.12
    hint.TextColor3, hint.Font, hint.TextScaled = Theme.TEXT, Enum.Font.GothamBold, true
    hint.Parent = gui
    Theme.corner(hint, 18)
    Theme.stroke(hint, Theme.BORDER, 2)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
    pad.PaddingTop, pad.PaddingBottom, pad.Parent = UDim.new(0, 5), UDim.new(0, 5), hint
    local function update()
        hint.Text = player:GetAttribute("JourneyHint") or ""
        hint.Visible = hint.Text ~= ""
    end
    player:GetAttributeChangedSignal("JourneyHint"):Connect(update)
    update()
end
return TutorialFlow
