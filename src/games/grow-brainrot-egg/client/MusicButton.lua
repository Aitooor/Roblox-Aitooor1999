--!strict
-- High-contrast circular arcade music toggle aligned cleanly next to the top strip.

local Players = game:GetService("Players")
local Theme = require(script.Parent.UiTheme)

local ON_BG = Color3.fromRGB(34, 138, 232)
local ON_STROKE = Color3.fromRGB(128, 226, 255)
local ON_DOT = Color3.fromRGB(58, 224, 132)

local OFF_BG = Color3.fromRGB(168, 44, 78)
local OFF_STROKE = Color3.fromRGB(255, 132, 162)
local OFF_DOT = Color3.fromRGB(238, 68, 96)

return function(gui: ScreenGui, audio: any): TextButton
    local btn = Instance.new("TextButton")
    btn.Name, btn.Text, btn.AutoButtonColor = "MusicToggle", "", false
    btn.BackgroundColor3, btn.ZIndex, btn.Parent = ON_BG, 10, gui
    Theme.corner(btn, 99)
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color, stroke.Thickness, stroke.Parent = ON_STROKE, 2.5, btn
    Theme.gloss(btn, ON_BG)
    Theme.feedback(btn)

    local note = Instance.new("TextLabel")
    note.Name, note.Size, note.BackgroundTransparency = "NoteIcon", UDim2.fromScale(1, 1), 1
    note.Font, note.TextSize, note.TextColor3 = Enum.Font.GothamBlack, 24, Color3.new(1, 1, 1)
    note.TextStrokeTransparency, note.TextStrokeColor3 = 0.25, Color3.fromRGB(12, 20, 44)
    note.Text, note.ZIndex, note.Parent = "\u{266B}", 14, btn

    local slash = Instance.new("Frame")
    slash.Name, slash.AnchorPoint = "MuteSlash", Vector2.new(0.5, 0.5)
    slash.Position, slash.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(30, 3.5)
    slash.Rotation, slash.BackgroundColor3, slash.BorderSizePixel = -45, Color3.new(1, 1, 1), 0
    slash.Visible, slash.ZIndex, slash.Parent = false, 15, btn
    Theme.corner(slash, 99)

    local dot = Instance.new("Frame")
    dot.Name, dot.AnchorPoint = "StatusDot", Vector2.new(1, 1)
    dot.Position, dot.Size = UDim2.new(1, 1, 1, 1), UDim2.fromOffset(11, 11)
    dot.BackgroundColor3, dot.BorderSizePixel, dot.ZIndex, dot.Parent = ON_DOT, 0, 15, btn
    Theme.corner(dot, 99)
    Theme.stroke(dot, Color3.fromRGB(14, 18, 34), 1.5)

    local function arrange()
        local compact = gui:GetAttribute("CompactHud") == true
        btn.AnchorPoint = if compact then Vector2.new(1, 0) else Vector2.new(0, 0)
        btn.Position = if compact then UDim2.new(1, -12, 0, 62) else UDim2.new(0.5, 218, 0, 9)
        btn.Size = if compact then UDim2.fromOffset(42, 42) else UDim2.fromOffset(46, 46)
    end
    arrange()
    local conn = gui:GetAttributeChangedSignal("CompactHud"):Connect(arrange)
    btn.Destroying:Connect(function()
        conn:Disconnect()
    end)

    local muted = Players.LocalPlayer:GetAttribute("MusicaSilenciada") == true
    local function apply()
        btn.BackgroundColor3 = if muted then OFF_BG else ON_BG
        stroke.Color = if muted then OFF_STROKE else ON_STROKE
        note.TextColor3 = if muted then Color3.new(0.82, 0.82, 0.82) else Color3.new(1, 1, 1)
        slash.Visible = muted
        dot.BackgroundColor3 = if muted then OFF_DOT else ON_DOT
        if audio.ambient then
            if muted then
                audio.ambient:Pause()
            else
                audio.ambient:Resume()
            end
        end
    end
    apply()

    btn.Activated:Connect(function()
        muted = not muted
        Players.LocalPlayer:SetAttribute("MusicaSilenciada", muted)
        apply()
    end)

    return btn
end
