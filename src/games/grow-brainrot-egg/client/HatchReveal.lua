--!strict
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Locale = game:GetService("LocalizationService").RobloxLocaleId
local shared = game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg
local Brainrots = require(shared.Brainrots)
local Mutations = require(shared.Mutations)
local Pack = require(shared.LocalePack)
local NumberFormat = require(script.Parent.NumberFormat)
local Theme = require(script.Parent.UiTheme)

local HIGH_RARITY = { Legendary = "🔥 LEGENDARY! 🔥", Mythic = "⭐ MYTHIC! ⭐", Secret = "🌈 SECRET! 🌈" }

local function piece(parent: Instance, size: UDim2, pos: UDim2, color: Color3, layer: number): Frame
    local f = Instance.new("Frame")
    f.Size, f.Position, f.AnchorPoint = size, pos, Vector2.new(0.5, 0.5)
    f.BackgroundColor3, f.ZIndex, f.Parent = color, layer, parent
    Theme.corner(f, 80)
    return f
end

local function celebrate(gui: ScreenGui, text: string, color: Color3)
    local flash = Instance.new("Frame")
    flash.Size, flash.BackgroundColor3, flash.BackgroundTransparency = UDim2.fromScale(1, 1), color, 0.55
    flash.ZIndex, flash.Parent = 79, gui
    Tween:Create(flash, TweenInfo.new(0.55), { BackgroundTransparency = 1 }):Play()
    local banner = Instance.new("TextLabel")
    banner.AnchorPoint, banner.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.22)
    banner.Size, banner.BackgroundColor3, banner.TextColor3 = UDim2.fromOffset(380, 48), Theme.BG_DARK, color
    banner.Font, banner.TextScaled, banner.Text, banner.ZIndex, banner.Parent =
        Enum.Font.GothamBlack, true, text, 86, gui
    Theme.corner(banner, 14)
    Theme.stroke(banner, color, 3)
    Tween:Create(banner, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(420, 56) }):Play()
    Debris:AddItem(flash, 0.65)
    Debris:AddItem(banner, 2.0)
end

local function reveal(gui: ScreenGui, parent: Frame, item: any, x: number)
    local b, m = assert(Brainrots.byId(item.id)), assert(Mutations.byId(item.mutation))
    local color = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    local accent = Color3.fromRGB(m.color[1], m.color[2], m.color[3])
    local center = UDim2.fromScale(x, 0.4)
    local egg = piece(parent, UDim2.fromOffset(74, 94), center, color, 82)
    Theme.stroke(egg, accent, 3)
    Theme.gradient(egg)
    for i = 1, 3 do
        piece(egg, UDim2.fromOffset(16, 16), UDim2.fromScale(i * 0.25, if i == 2 then 0.32 else 0.62), accent, 83)
    end
    egg.Rotation = -16
    local wobble = TweenInfo.new(0.07, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true)
    Tween:Create(egg, wobble, { Rotation = 16 }):Play()
    task.wait(0.44)
    if not parent.Parent then
        return
    end
    egg:Destroy()
    local high = HIGH_RARITY[b.rarity]
    if high then
        celebrate(gui, high, color)
    end
    local flash = piece(parent, UDim2.fromOffset(36, 36), center, if high then color else Color3.new(1, 1, 1), 81)
    local burst = if high then 230 else 170
    Tween:Create(flash, TweenInfo.new(0.35), { Size = UDim2.fromOffset(burst, burst), BackgroundTransparency = 1 })
        :Play()
    local face = piece(parent, UDim2.fromOffset(10, 10), center, color, 82)
    Theme.stroke(face, accent, 3)
    for _, side in { -1, 1 } do
        local eye =
            piece(face, UDim2.fromScale(0.36, 0.42), UDim2.fromScale(0.5 + side * 0.21, 0.42), Color3.new(1, 1, 1), 83)
        piece(eye, UDim2.fromScale(0.55, 0.65), UDim2.fromScale(0.52, 0.56), Theme.BG_DARK, 84)
    end
    piece(face, UDim2.fromScale(0.21, 0.12), UDim2.fromScale(0.5, 0.78), Theme.BG_DARK, 83)
    Tween:Create(face, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(90, 86) }):Play()
    local label = Instance.new("TextLabel")
    label.AnchorPoint, label.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(x, 0.85)
    label.Size, label.BackgroundColor3, label.TextColor3 = UDim2.fromOffset(178, 58), Theme.BG_DARK, accent
    label.TextScaled, label.Font = true, Enum.Font.GothamBold
    local sold = if item.sold > 0
        then "\n+" .. NumberFormat.compact(item.sold) .. " " .. Pack.t(Locale, "coins")
        else ""
    label.Text = b.name .. "\n" .. b.rarity .. " · " .. Pack.t(Locale, m.nameKey) .. sold
    label.ZIndex, label.Parent = 85, parent
    Theme.corner(label, 12)
end

return function(gui: ScreenGui, event: RemoteEvent)
    local previous: Frame? = nil
    event.OnClientEvent:Connect(function(items)
        if previous then
            previous:Destroy()
        end
        local row = piece(gui, UDim2.fromOffset(552, 210), UDim2.fromScale(0.5, 0.45), Theme.BG_DARK, 80)
        row.BackgroundTransparency, previous = 1, row
        for i, item in items do
            task.spawn(reveal, gui, row, item, 0.5 + (i - (#items + 1) / 2) / 3)
        end
        Debris:AddItem(row, 2.2)
    end)
end
