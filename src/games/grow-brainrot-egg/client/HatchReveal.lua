--!strict
local Tween = game:GetService("TweenService")
local Locale = game:GetService("LocalizationService").RobloxLocaleId
local shared = game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg
local Brainrots = require(shared.Brainrots)
local Mutations = require(shared.Mutations)
local Pack = require(shared.LocalePack)
local Theme = require(script.Parent.UiTheme)

local function piece(parent: Instance, size: UDim2, pos: UDim2, color: Color3, layer: number): Frame
    local f = Instance.new("Frame")
    f.Size, f.Position, f.AnchorPoint = size, pos, Vector2.new(0.5, 0.5)
    f.BackgroundColor3, f.ZIndex, f.Parent = color, layer, parent
    Theme.corner(f, 80)
    return f
end

local function reveal(parent: Frame, item: any, x: number)
    local b = assert(Brainrots.byId(item.id))
    local m = assert(Mutations.byId(item.mutation))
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
    Tween:Create(egg, TweenInfo.new(0.07, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true), {
        Rotation = 16,
    }):Play()
    task.wait(0.44)
    if not parent.Parent then
        return
    end
    egg:Destroy()
    local flash = piece(parent, UDim2.fromOffset(36, 36), center, Color3.new(1, 1, 1), 81)
    Tween:Create(flash, TweenInfo.new(0.35), { Size = UDim2.fromOffset(170, 170), BackgroundTransparency = 1 }):Play()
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
    label.Size = UDim2.fromOffset(178, 58)
    label.BackgroundColor3, label.TextColor3 = Theme.BG_DARK, accent
    label.TextScaled, label.Font = true, Enum.Font.GothamBold
    label.Text = b.name .. "\n" .. b.rarity .. " · " .. Pack.t(Locale, m.nameKey)
    if item.sold > 0 then
        label.Text ..= "\n+" .. item.sold .. " " .. Pack.t(Locale, "coins")
    end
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
        row.BackgroundTransparency = 1
        previous = row
        for i, item in items do
            task.spawn(reveal, row, item, 0.5 + (i - (#items + 1) / 2) / 3)
        end
        game:GetService("Debris"):AddItem(row, 2.1)
    end)
end
