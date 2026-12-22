--!strict
-- Compact glossy HUD button to open the Emotes quick wheel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.SimulatorTheme)
local Visual = require(script.Parent.Parent.Ui.Visual)
local EmotesText = require(script.Parent.EmotesText)

local function rgb(t: { number }): Color3
    return Color3.fromRGB(t[1], t[2], t[3])
end

local function buildHudButton(gui: ScreenGui, onToggle: () -> ())
    local btn = Instance.new("TextButton")
    btn.Name, btn.Text, btn.AutoButtonColor = "EmotesHudButton", "", false
    btn.AnchorPoint = Vector2.new(1, 0.5)
    btn.Size = UDim2.fromOffset(118, 46)
    btn.BackgroundColor3 = Color3.fromRGB(168, 72, 232)
    btn.Parent = gui
    Visual.corner(btn, 14)
    Visual.stroke(btn, rgb(Theme.Accent), 2.5)
    Visual.gloss(btn, btn.BackgroundColor3)
    Visual.feedback(btn)

    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.Position = UDim2.new(1, -12, 1, 0), UDim2.fromOffset(6, 0)
    lbl.BackgroundTransparency, lbl.ZIndex = 1, 3
    lbl.Font, lbl.TextScaled, lbl.TextColor3 = Enum.Font.GothamBlack, true, Color3.new(1, 1, 1)
    lbl.TextStrokeTransparency, lbl.Text = 0.25, "\u{1F483} " .. EmotesText.t("emotes_btn", "EMOTES")
    EmotesText.onChange(function()
        lbl.Text = "\u{1F483} " .. EmotesText.t("emotes_btn", "EMOTES")
    end)
    lbl.Parent = btn

    local cap = Instance.new("UITextSizeConstraint")
    cap.MaxTextSize, cap.Parent = 14, lbl

    local hint = Instance.new("TextLabel")
    hint.Size, hint.AnchorPoint = UDim2.fromOffset(22, 18), Vector2.new(1, 0)
    hint.Position = UDim2.new(1, 4, 0, -6)
    hint.BackgroundColor3 = rgb(Theme.Background)
    hint.Font, hint.TextSize, hint.TextColor3 = Enum.Font.GothamBold, 11, rgb(Theme.Accent)
    hint.Text, hint.ZIndex, hint.Parent = "B", 5, btn
    Visual.corner(hint, 6)
    Visual.stroke(hint, rgb(Theme.Accent), 1.5)

    local function arrange()
        local compact = gui:GetAttribute("CompactHud") == true
        hint.Visible = not compact
        btn.Size = if compact then UDim2.fromOffset(96, 40) else UDim2.fromOffset(118, 46)
        btn.Position = if gui:GetAttribute("TopHudRails")
            then UDim2.new(1, -14, 0, 196)
            else UDim2.new(1, -14, if compact then 0.36 else 0.4, 96)
    end
    arrange()
    local conn = gui:GetAttributeChangedSignal("CompactHud"):Connect(arrange)
    local rails = gui:GetAttributeChangedSignal("TopHudRails"):Connect(arrange)
    btn.Destroying:Connect(function()
        conn:Disconnect()
        rails:Disconnect()
    end)
    btn.Activated:Connect(onToggle)

    return {
        button = btn,
        setActive = function(isActive: boolean)
            btn.BackgroundColor3 = if isActive then Color3.fromRGB(232, 72, 164) else Color3.fromRGB(168, 72, 232)
        end,
    }
end

return buildHudButton
