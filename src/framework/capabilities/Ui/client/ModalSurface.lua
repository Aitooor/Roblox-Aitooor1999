--!strict
local Visual = require(script.Parent.Visual)
type Colors = { dark: Color3, surface: Color3, border: Color3, close: Color3, text: Color3 }

return function(parent: ScreenGui, title: string, onClose: () -> (), colors: Colors): Frame
    local frame = Instance.new("Frame")
    frame.Name, frame.Size, frame.AnchorPoint = "Modal", UDim2.fromOffset(620, 390), Vector2.new(0.5, 0.5)
    frame.Position, frame.BackgroundColor3 = UDim2.fromScale(0.5, 0.5), colors.dark
    frame.Visible, frame.ClipsDescendants, frame.Parent = false, true, parent
    Visual.corner(frame, 16)
    Visual.stroke(frame, colors.border, 3)
    local gradient = Instance.new("UIGradient")
    gradient.Color, gradient.Rotation, gradient.Parent = ColorSequence.new(colors.surface, colors.dark), 90, frame

    local bar = Instance.new("Frame")
    bar.Name, bar.Size, bar.BackgroundColor3 = "HeaderBar", UDim2.new(1, 0, 0, 46), colors.surface
    bar.BorderSizePixel, bar.Parent = 0, frame
    Visual.gloss(bar, colors.surface)
    local label = Instance.new("TextLabel")
    label.Text, label.Size, label.Position = title, UDim2.new(1, -76, 0, 44), UDim2.fromOffset(20, 2)
    label.BackgroundTransparency, label.TextColor3 = 1, colors.text
    label.Font, label.TextSize, label.ZIndex = Enum.Font.GothamBlack, 22, 3
    label.TextXAlignment, label.TextTruncate, label.Parent = Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, frame
    local close = Instance.new("TextButton")
    close.Name, close.Text = "CloseModal", "×"
    close.Position, close.Size = UDim2.new(1, -48, 0, 6), UDim2.fromOffset(38, 34)
    close.BackgroundColor3, close.TextColor3 = colors.close, colors.text
    close.Font, close.TextSize, close.BorderSizePixel, close.ZIndex = Enum.Font.GothamBold, 26, 0, 4
    close.Parent = frame
    Visual.corner(close, 9)
    Visual.stroke(close, colors.close:Lerp(Color3.new(1, 1, 1), 0.35), 2)
    Visual.feedback(close)
    close.Activated:Connect(onClose)
    return frame
end
