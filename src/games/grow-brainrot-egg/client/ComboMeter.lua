--!strict
-- Live hit combo pill with punch animation for meteor smashing.

local TweenService = game:GetService("TweenService")
local UiTheme = require(script.Parent.UiTheme)

local ComboMeter = {}

function ComboMeter.build(gui: ScreenGui): () -> ()
    local frame = Instance.new("Frame")
    frame.Name = "ComboMeter"
    frame.Size = UDim2.fromOffset(120, 34)
    frame.AnchorPoint = Vector2.new(1, 0.5)
    frame.Position = UDim2.new(1, -16, 0.59, 0)
    frame.BackgroundColor3 = UiTheme.BG_TOP
    frame.Visible = false
    frame.Parent = gui
    UiTheme.corner(frame, 14)
    UiTheme.stroke(frame, UiTheme.GOLD, 2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = UiTheme.GOLD
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextScaled = true
    lbl.Parent = frame

    local count = 0
    local lastHit = 0
    local token = 0

    return function()
        local now = os.clock()
        if now - lastHit > 2.2 then
            count = 0
        end
        lastHit = now
        count += 1
        token += 1
        local myToken = token

        gui:SetAttribute("ShowCombo", count >= 2)
        if count < 2 then
            return
        end
        local hot = count >= 10
        lbl.Text = (if hot then "💥 x" else "🔥 x") .. tostring(count) .. " COMBO"
        lbl.TextColor3 = if hot then Color3.fromRGB(255, 92, 168) else UiTheme.GOLD
        frame.Size = UDim2.fromOffset(126, 38)
        TweenService:Create(
            frame,
            TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Size = UDim2.fromOffset(120, 34) }
        ):Play()

        task.delay(2.3, function()
            if token == myToken then
                gui:SetAttribute("ShowCombo", false)
                count = 0
            end
        end)
    end
end

return ComboMeter
