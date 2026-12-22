--!strict
-- Emote catalog card builder and action button helper.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local Visual = require(script.Parent.Parent.Ui.Visual)
local EmotesText = require(script.Parent.EmotesText)

local MenuCard = {}

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

function MenuCard.button(parent: Instance, txt: string, col: Color3, pos: UDim2, sz: UDim2, fn: () -> ()): TextButton
    local b = Instance.new("TextButton")
    b.Text, b.Position, b.Size, b.BackgroundColor3 = txt, pos, sz, col
    b.Font, b.TextScaled, b.TextColor3, b.AutoButtonColor, b.ZIndex =
        Enum.Font.GothamBlack, true, Color3.new(1, 1, 1), false, 4
    b.Parent = parent
    Visual.corner(b, 8)
    Visual.stroke(b, col:Lerp(Color3.new(1, 1, 1), 0.35), 1.5, Enum.ApplyStrokeMode.Border)
    Visual.feedback(b)
    b.Activated:Connect(fn)
    return b
end

function MenuCard.build(parent: Instance, order: number, row: any, coins: number, cb: any): TextButton
    local card = Instance.new("Frame")
    card.LayoutOrder, card.BackgroundColor3, card.Parent =
        order, rgb(Theme.Surface):Lerp(rgb(Theme.Background), 0.4), parent
    Visual.corner(card, 12)
    Visual.stroke(card, rgb(row.Accent), 2)

    local icon = Instance.new("TextLabel")
    icon.Size, icon.Position, icon.BackgroundTransparency = UDim2.fromOffset(52, 52), UDim2.fromOffset(10, 10), 1
    icon.Font, icon.TextSize, icon.Text, icon.Parent = Enum.Font.GothamBlack, 34, row.Icon, card

    local title = Instance.new("TextLabel")
    title.Position, title.Size, title.BackgroundTransparency = UDim2.fromOffset(66, 14), UDim2.new(1, -76, 0, 24), 1
    title.Font, title.TextScaled, title.TextXAlignment = Enum.Font.GothamBlack, true, Enum.TextXAlignment.Left
    title.TextColor3, title.Text, title.Parent = Color3.new(1, 1, 1), EmotesText.t("emote_" .. row.Id, row.Title), card

    local cat = Instance.new("TextLabel")
    cat.Position, cat.Size, cat.BackgroundTransparency = UDim2.fromOffset(66, 38), UDim2.new(1, -76, 0, 18), 1
    cat.Font, cat.TextSize, cat.TextXAlignment = Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left
    cat.TextColor3, cat.Text, cat.Parent = rgb(Theme.Muted), row.Category, card

    if row.Owned then
        local playB = MenuCard.button(
            card,
            "\u{25B6} " .. EmotesText.t("emotes_play", "PLAY"),
            Color3.fromRGB(42, 190, 123),
            UDim2.new(0, 10, 1, -44),
            UDim2.new(0.5, -14, 0, 34),
            function()
                cb.onPlay(row.Id)
            end
        )
        local eqTxt = if row.Slot then `\u{2713} #{row.Slot}` else "\u{2B50} RUEDA"
        local eqCol = if row.Slot then Color3.fromRGB(168, 72, 232) else Color3.fromRGB(64, 118, 210)
        MenuCard.button(card, eqTxt, eqCol, UDim2.new(0.5, 4, 1, -44), UDim2.new(0.5, -14, 0, 34), function()
            cb.onToggleEquip(row.Id, row.Slot)
        end)
        return playB
    end
    local buyCol = if coins >= row.Cost then Color3.fromRGB(232, 168, 28) else rgb(Theme.Disabled)
    return MenuCard.button(card, `$ {row.Cost}`, buyCol, UDim2.new(0, 10, 1, -44), UDim2.new(1, -20, 0, 34), function()
        cb.onUnlock(row.Id)
    end)
end

return MenuCard
