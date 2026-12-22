--!strict
local Look = require(script.Parent.WheelLook)
local Visual = require(script.Parent.Parent.Ui.Visual)

local function disc(parent: Instance, size: number, z: number): Frame
    local frame = Instance.new("Frame")
    frame.AnchorPoint, frame.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    frame.Size, frame.ZIndex, frame.Parent = UDim2.fromOffset(size, size), z, parent
    return frame
end

return function(hub: Frame)
    local dial = disc(hub, 324, 11)
    dial.Name = "RadialDial"
    dial.Position = UDim2.new(0.5, 0, 0, 196)
    dial.BackgroundColor3, dial.BackgroundTransparency = Color3.new(1, 1, 1), 0.08
    local outline, shade = Look.plate(dial, 999, Look.violet, 3)
    outline.Transparency = 0.48
    Look.color(shade, Color3.fromRGB(49, 37, 100), Look.ink)
    local track = disc(dial, 267, 12)
    track.BackgroundTransparency = 1
    local orbit = Look.plate(track, 999, Look.cyan, 2)
    orbit.Transparency = 0.69
    for i = 1, 8 do
        local angle = math.rad(i * 45 + 22.5)
        local dash = Instance.new("Frame")
        dash.AnchorPoint, dash.Rotation = Vector2.new(0.5, 0.5), math.deg(angle)
        dash.Position = UDim2.new(0.5, math.cos(angle) * 148, 0.5, math.sin(angle) * 148)
        dash.Size, dash.BorderSizePixel = UDim2.fromOffset(10, 4), 0
        dash.BackgroundColor3, dash.ZIndex, dash.Parent = Look.violet, 13, dial
        Visual.corner(dash, 3)
    end

    local center = Instance.new("TextButton")
    center.Name, center.Text, center.AutoButtonColor = "CenterButton", "", false
    center.AnchorPoint, center.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
    center.Size, center.BackgroundColor3 = UDim2.fromOffset(130, 130), Color3.new(1, 1, 1)
    center.ZIndex, center.Parent = 14, dial
    local rim, gradient = Look.plate(center, 999, Look.cyan, 3)
    Visual.feedback(center)
    Look.focus(center)
    local icon = Look.text(center, "", 37, UDim2.fromOffset(12, 12), UDim2.fromOffset(106, 49), 16)
    local title = Look.text(center, "", 14, UDim2.fromOffset(7, 63), UDim2.fromOffset(116, 22), 16)
    title.TextScaled = true
    local clamp = Instance.new("UITextSizeConstraint")
    clamp.MinTextSize, clamp.MaxTextSize, clamp.Parent = 9, 15, title
    local action = Look.text(center, "", 11, UDim2.fromOffset(12, 89), UDim2.fromOffset(106, 21), 16)

    return {
        container = dial,
        button = center,
        show = function(row: any, playing: boolean)
            local color = if row then Look.tint(row.Accent) else Look.violet
            icon.Text = if row then row.Icon else "+"
            title.Text = if row then row.Title else "ESPACIO LIBRE"
            action.Text = if playing then "PARAR" elseif row then "REPRODUCIR" else "EQUIPAR"
            action.TextColor3, rim.Color = Look.yellow, color:Lerp(Look.white, 0.3)
            Look.color(gradient, Look.night:Lerp(color, 0.46), Look.ink)
        end,
    }
end
