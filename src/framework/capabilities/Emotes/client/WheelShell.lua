--!strict
local Look = require(script.Parent.WheelLook)
local Visual = require(script.Parent.Parent.Ui.Visual)
local Dial = require(script.Parent.WheelDial)
local EmotesText = require(script.Parent.EmotesText)
local UserInputService = game:GetService("UserInputService")

local function action(parent: GuiObject, name: string, caption: string, width: number, tint: Color3)
    local button = Instance.new("TextButton")
    button.Name, button.Text, button.AutoButtonColor = name, "", false
    button.Size, button.BackgroundColor3, button.ZIndex = UDim2.fromOffset(width, 44), Color3.new(1, 1, 1), 18
    local _, gradient = Look.plate(button, 14, tint, 2)
    Look.color(gradient, tint:Lerp(Look.night, 0.48), Look.ink:Lerp(tint, 0.24))
    Visual.feedback(button)
    button.Parent = parent
    return button, Look.text(button, caption, 14, UDim2.new(), UDim2.fromScale(1, 1), 19)
end

return function(gui: ScreenGui)
    local backdrop = Instance.new("TextButton")
    backdrop.Name, backdrop.Text, backdrop.AutoButtonColor = "EmotesWheelBackdrop", "", false
    backdrop.Size, backdrop.BackgroundColor3 = UDim2.fromScale(1, 1), Color3.fromRGB(8, 11, 33)
    backdrop.BackgroundTransparency, backdrop.Visible, backdrop.ZIndex, backdrop.Parent = 0.48, false, 10, gui
    backdrop.Selectable = false
    local fade = Instance.new("UIGradient")
    fade.Rotation = 90
    fade.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.16, 0.05),
        NumberSequenceKeypoint.new(1, 0.22),
    })
    fade.Parent = backdrop
    backdrop:GetPropertyChangedSignal("Visible"):Connect(function()
        gui:SetAttribute("WheelOpen", backdrop.Visible)
    end)

    local hub = Instance.new("Frame")
    hub.Name, hub.AnchorPoint, hub.BackgroundTransparency = "EmotesWheel", Vector2.new(0.5, 0.5), 1
    hub.Position, hub.Size, hub.ZIndex, hub.Parent = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(392, 420), 11, backdrop
    hub.Active = true
    local title =
        Look.text(hub, EmotesText.t("emotes_title", "EMOTES"), 22, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 27), 18)
    title.TextStrokeColor3, title.TextStrokeTransparency = Look.ink, 0.35
    local close, closeText = action(hub, "CloseWheel", "×", 44, Look.cyan)
    closeText.TextSize, close.Position = 26, UDim2.new(1, -52, 0, 0)
    local dial = Dial(hub)
    local footer = Instance.new("Frame")
    footer.Name = "Actions"
    footer.Size, footer.Position = UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 374)
    footer.BackgroundTransparency, footer.ZIndex, footer.Parent = 1, 17, hub
    local layout = Instance.new("UIListLayout")
    layout.FillDirection, layout.HorizontalAlignment = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center
    layout.Padding, layout.Parent = UDim.new(0, 10), footer
    local menu, menuText = action(footer, "OpenCatalog", "CATÁLOGO", 168, Look.violet)
    local stop, stopText = action(footer, "StopEmote", "PARAR", 104, Color3.fromRGB(251, 106, 158))
    stop.Visible = false
    local function hints()
        local gamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
        local menuLabel = EmotesText.t("emotes_title", "EMOTES")
        local stopLabel = EmotesText.t("emotes_stop", "STOP")
        title.Text = menuLabel
        menuText.Text = if gamepad then "Y   " .. menuLabel else menuLabel
        stopText.Text = if gamepad then "X   " .. stopLabel else stopLabel
    end
    EmotesText.onChange(hints)
    local conn = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(hints)
    hub.Destroying:Once(function()
        conn:Disconnect()
    end)
    hints()
    Look.appear(hub, gui, backdrop)
    return backdrop, hub, dial, menu, stop, close
end
