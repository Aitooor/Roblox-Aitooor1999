--!strict
-- Circular arcade language button positioned cleanly next to MusicButton.

local ClientLocale = require(script.Parent.ClientLocale)
local buildMenu = require(script.Parent.LanguageMenu)
local Theme = require(script.Parent.UiTheme)

local BG = Color3.fromRGB(68, 86, 214)
local STROKE = Color3.fromRGB(168, 198, 255)

return function(gui: ScreenGui, setRemote: RemoteEvent?): TextButton
    ClientLocale.bindRemote(setRemote)
    local toggleMenu = buildMenu(gui)

    local btn = Instance.new("TextButton")
    btn.Name, btn.Text, btn.AutoButtonColor = "LanguageToggle", "", false
    btn.BackgroundColor3, btn.ZIndex, btn.Parent = BG, 10, gui
    Theme.corner(btn, 99)
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color, stroke.Thickness, stroke.Parent = STROKE, 2.5, btn
    Theme.gloss(btn, BG)
    Theme.feedback(btn)

    local globe = Instance.new("TextLabel")
    globe.Name, globe.Size, globe.Position = "Globe", UDim2.fromScale(1, 0.56), UDim2.fromOffset(0, 2)
    globe.BackgroundTransparency, globe.Font, globe.TextSize = 1, Enum.Font.GothamBlack, 18
    globe.TextColor3, globe.Text, globe.ZIndex, globe.Parent = Color3.new(1, 1, 1), "\u{1F310}", 16, btn

    local badge = Instance.new("TextLabel")
    badge.Name, badge.Size, badge.Position = "Code", UDim2.fromScale(1, 0.4), UDim2.fromScale(0, 0.54)
    badge.BackgroundTransparency, badge.Font, badge.TextSize = 1, Enum.Font.GothamBlack, 11
    badge.TextColor3, badge.TextStrokeTransparency = Color3.new(1, 1, 1), 0.2
    badge.TextStrokeColor3, badge.ZIndex, badge.Parent = Color3.fromRGB(12, 20, 44), 16, btn

    btn.Position = UDim2.new(0.5, 272, 0, 9)
    local function arrange()
        local compact = gui:GetAttribute("CompactHud") == true
        btn.Size = if compact then UDim2.fromOffset(42, 42) else UDim2.fromOffset(46, 46)
    end
    arrange()
    local conn = gui:GetAttributeChangedSignal("CompactHud"):Connect(arrange)
    btn.Destroying:Connect(function()
        conn:Disconnect()
    end)

    local function sync()
        badge.Text = string.upper(ClientLocale.get())
    end
    sync()
    ClientLocale.onChange(sync)
    btn.Activated:Connect(toggleMenu)
    return btn
end
