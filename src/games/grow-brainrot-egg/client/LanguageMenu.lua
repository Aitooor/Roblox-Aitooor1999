--!strict
-- Centered 12-language selector modal with Auto (device) + native names.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local ClientLocale = require(script.Parent.ClientLocale)
local Theme = require(script.Parent.UiTheme)

local ACTIVE_BG = Color3.fromRGB(46, 178, 122)
local IDLE_BG = Color3.fromRGB(36, 44, 78)
local BG = Color3.fromRGB(18, 22, 42)
local GOLD = Color3.fromRGB(255, 206, 56)

return function(gui: ScreenGui): () -> ()
    local layer = Instance.new("ScreenGui")
    layer.Name, layer.ResetOnSpawn, layer.IgnoreGuiInset = "LanguageMenuGui", false, true
    layer.DisplayOrder, layer.Parent = 50, gui.Parent

    local backdrop = Instance.new("Frame")
    backdrop.Name, backdrop.Size = "LanguageMenu", UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3, backdrop.BackgroundTransparency = Color3.new(0, 0, 0), 0.45
    backdrop.Visible, backdrop.ZIndex, backdrop.Parent = false, 40, layer

    local panel = Instance.new("Frame")
    panel.Name, panel.AnchorPoint = "Panel", Vector2.new(0.5, 0.5)
    panel.Position, panel.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(420, 326)
    panel.BackgroundColor3, panel.ZIndex, panel.Parent = BG, 41, backdrop
    Theme.corner(panel, 18)
    Theme.stroke(panel, GOLD, 2.5)

    local title = Instance.new("TextLabel")
    title.Name, title.BackgroundTransparency = "Title", 1
    title.Position, title.Size = UDim2.fromOffset(18, 10), UDim2.new(1, -72, 0, 34)
    title.Font, title.TextSize, title.TextXAlignment = Enum.Font.GothamBlack, 20, Enum.TextXAlignment.Left
    title.TextColor3, title.ZIndex, title.Parent = Color3.new(1, 1, 1), 42, panel

    local close = Instance.new("TextButton")
    close.Name, close.Text = "Close", "X"
    close.Position, close.Size = UDim2.new(1, -46, 0, 10), UDim2.fromOffset(34, 34)
    close.BackgroundColor3, close.TextColor3 = Color3.fromRGB(190, 52, 82), Color3.new(1, 1, 1)
    close.Font, close.TextSize, close.ZIndex, close.Parent = Enum.Font.GothamBlack, 18, 42, panel
    Theme.corner(close, 99)

    local buttons: { [string]: TextButton } = {}
    local function makeBtn(key: string, label: string, pos: UDim2, size: UDim2): TextButton
        local b = Instance.new("TextButton")
        b.Name, b.Text, b.AutoButtonColor = "Lang_" .. key, label, false
        b.Position, b.Size, b.ZIndex, b.Parent = pos, size, 42, panel
        b.Font, b.TextSize, b.TextColor3 = Enum.Font.GothamBold, 14, Color3.new(1, 1, 1)
        b.BackgroundColor3 = IDLE_BG
        Theme.corner(b, 10)
        Theme.feedback(b)
        b.Activated:Connect(function()
            ClientLocale.set(key)
            backdrop.Visible = false
        end)
        buttons[key] = b
        return b
    end

    local autoBtn = makeBtn("auto", "", UDim2.fromOffset(18, 52), UDim2.new(1, -36, 0, 36))
    for i, lang in LocalePack.LANGUAGES do
        local col = (i - 1) % 3
        local row = math.floor((i - 1) / 3)
        makeBtn(
            lang.code,
            lang.badge .. "  " .. lang.native,
            UDim2.fromOffset(18 + col * 130, 98 + row * 54),
            UDim2.fromOffset(122, 46)
        )
    end

    local function refresh()
        title.Text = "\u{1F310} " .. ClientLocale.t("language")
        autoBtn.Text = "\u{2728} " .. ClientLocale.t("lang_auto")
        local isAuto, cur = ClientLocale.isAuto(), ClientLocale.get()
        for k, b in buttons do
            local active = if k == "auto" then isAuto else (not isAuto and k == cur)
            b.BackgroundColor3 = if active then ACTIVE_BG else IDLE_BG
        end
    end
    refresh()
    ClientLocale.onChange(refresh)
    close.Activated:Connect(function()
        backdrop.Visible = false
    end)

    return function()
        refresh()
        backdrop.Visible = not backdrop.Visible
    end
end
