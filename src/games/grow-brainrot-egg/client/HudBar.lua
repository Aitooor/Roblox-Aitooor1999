--!strict
-- Quick-action sidebar buttons for GrowBrainrotEgg HUD (mobile-safe spacing).

local UiTheme = require(script.Parent.UiTheme)

local HudBar = {}

function HudBar.build(gui: ScreenGui, t: (string) -> string, onOpen: (string) -> ())
    local bar = Instance.new("Frame")
    bar.Name = "EggTabs"
    bar.Size = UDim2.fromOffset(98, 322)
    bar.AnchorPoint = Vector2.new(0, 0.5)
    bar.Position = UDim2.new(0, 14, 0.5, 0)
    bar.BackgroundTransparency = 1
    bar.Parent = gui

    local tabs = {
        { id = "tools", label = t("tools"), color = Color3.fromRGB(58, 128, 214) },
        { id = "eggs", label = t("eggs"), color = Color3.fromRGB(58, 186, 128) },
        { id = "fuse", label = t("fuse"), color = Color3.fromRGB(236, 98, 255) },
        { id = "book", label = t("collection"), color = Color3.fromRGB(168, 92, 232) },
        { id = "rebirth", label = t("rebirth"), color = Color3.fromRGB(224, 138, 42) },
        { id = "avatars", label = t("avatars"), color = Color3.fromRGB(224, 72, 168) },
        { id = "store", label = t("store"), color = Color3.fromRGB(238, 182, 42) },
        { id = "rewards", label = t("rewards"), color = Color3.fromRGB(72, 206, 224) },
        { id = "trade", label = t("trade"), color = Color3.fromRGB(98, 198, 92) },
    }
    for i, item in ipairs(tabs) do
        local pos = UDim2.fromOffset(0, (i - 1) * 36)
        local btn = UiTheme.pillButton(bar, item.label, item.color, pos, UDim2.fromOffset(98, 32))
        btn.Name = item.id
        btn.LayoutOrder = i
        btn.Activated:Connect(function()
            onOpen(item.id)
        end)
    end
end

return HudBar
