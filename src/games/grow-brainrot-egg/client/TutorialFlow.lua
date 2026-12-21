--!strict
-- Lightweight 10-second 3-step visual onboarding banner.

local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local UiTheme = require(script.Parent.UiTheme)

local TutorialFlow = {}

function TutorialFlow.start(gui: ScreenGui)
    local banner = Instance.new("TextLabel")
    banner.Size = UDim2.fromOffset(360, 40)
    banner.AnchorPoint = Vector2.new(0.5, 1)
    banner.Position = UDim2.new(0.5, 0, 1, -24)
    banner.BackgroundColor3 = UiTheme.BG_DARK
    banner.TextColor3 = UiTheme.GOLD
    banner.Font = Enum.Font.GothamBlack
    banner.TextSize = 16
    banner.Parent = gui
    UiTheme.corner(banner, 12)
    UiTheme.stroke(banner, UiTheme.BORDER, 2)

    local loc = LocalizationService.RobloxLocaleId
    local steps = { "tutorial_1", "tutorial_2", "tutorial_3" }
    task.spawn(function()
        for _, key in ipairs(steps) do
            banner.Text = LocalePack.t(loc, key)
            task.wait(4)
        end
        banner:Destroy()
    end)
end

return TutorialFlow
