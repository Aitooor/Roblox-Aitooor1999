--!strict
-- Quick-action sidebar buttons for GrowBrainrotEgg HUD.

local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(98, 250)
    bar.AnchorPoint = Vector2.new(0, 0.5)
    bar.Position = UDim2.new(0, 14, 0.5, 0)
    bar.BackgroundTransparency = 1
    bar.Parent = gui

    local tabs = {
        { id = "tools", label = t("tools"), color = Color3.fromRGB(58, 128, 214) },
        { id = "eggs", label = t("eggs"), color = Color3.fromRGB(58, 186, 128) },
        { id = "book", label = t("collection"), color = Color3.fromRGB(168, 92, 232) },
        { id = "rebirth", label = t("rebirth"), color = Color3.fromRGB(224, 138, 42) },
        { id = "avatars", label = t("avatars"), color = Color3.fromRGB(224, 72, 168) },
    }
    for i, item in ipairs(tabs) do
        local pos = UDim2.fromOffset(0, (i - 1) * 50)
        local btn = UiTheme.pillButton(bar, item.label, item.color, pos, UDim2.fromOffset(98, 42))
        btn.Activated:Connect(function()
            onOpen(item.id)
        end)
    end
end

return HudBar
