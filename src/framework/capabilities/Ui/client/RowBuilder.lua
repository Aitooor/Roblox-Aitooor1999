--!strict
-- RowBuilder: one themed row (label, value, action button).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Look = require(script.Parent.Look)
local Types = require(script.Parent.Types)

local function buildRow(theme: Theme.Spec, parent: Instance): Types.RowView
    local frame = Instance.new("Frame")
    frame.Name = "Row"
    frame.Size = UDim2.new(1, 0, 0, theme.RowHeight)
    frame.LayoutOrder = 0
    Look.style(frame, theme, { theme.Surface[1] + 8, theme.Surface[2] + 8, theme.Surface[3] + 12 })

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(0.55, 1)
    label.Position = UDim2.fromOffset(12, 0)
    label.Text = ""
    Look.text(label, theme.TextSize, theme.Text, theme.Font)
    label.Parent = frame

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(0.45, -132, 1, 0)
    value.Position = UDim2.fromScale(0.55, 0)
    value.Text = ""
    Look.text(value, theme.TextSize, theme.Muted, theme.Font)
    value.Parent = frame

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(112, theme.RowHeight - 12)
    button.Position = UDim2.new(1, -124, 0.5, -(theme.RowHeight - 12) / 2)
    button.Text = ""
    button.AutoButtonColor = true
    button.Selectable = true
    Look.text(button, theme.ButtonSize, theme.Text, theme.Font)
    button.TextXAlignment = Enum.TextXAlignment.Center
    Look.style(button, theme, theme.Accent, theme.Corner - 2)
    button.Parent = frame

    frame.Parent = parent
    return { frame = frame, label = label, value = value, button = button }
end

return buildRow
