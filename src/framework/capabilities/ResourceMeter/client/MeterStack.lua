--!strict
-- MeterStack (client): stacks themed resource meter bars above the bottom HP bar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeterBar = require(script.Parent.MeterBar)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Vitals = require(ReplicatedStorage.Framework.Capability.ResourceMeter.Vitals)

local MeterStack = {}

function MeterStack.build(meters: { Vitals.MeterSpec }, theme: Theme.Spec): (ScreenGui, (any) -> ())
    local gui = Instance.new("ScreenGui")
    gui.Name = "ResourceMeter"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

    local stack = Instance.new("Frame")
    stack.Name = "MetersStack"
    stack.AnchorPoint = Vector2.new(0.5, 1)
    stack.Position = UDim2.new(0.5, 0, 1, -76)
    stack.Size = UDim2.fromOffset(280, 0)
    stack.AutomaticSize = Enum.AutomaticSize.Y
    stack.BackgroundTransparency = 1
    stack.BorderSizePixel = 0
    stack.Parent = gui

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 4)
    layout.Parent = stack

    local radius = if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner - 2)
    local widgets: { MeterBar.Widget } = {}
    for index, meter in ipairs(meters) do
        table.insert(widgets, MeterBar.create(stack, meter, theme, index, radius))
    end

    local function update(payload: any)
        if type(payload) ~= "table" then
            return
        end
        for _, widget in ipairs(widgets) do
            local spec = widget.spec
            local value = if type(payload[spec.Id]) == "number" then payload[spec.Id] else spec.Start
            local clamped = math.clamp(value, 0, math.max(0, spec.Max))
            widget.fill.Size = UDim2.fromScale(Vitals.ratio(payload, meters, spec.Id), 1)
            widget.label.Text = `{spec.Title}: {math.round(clamped)} / {math.round(spec.Max)}`
        end
    end

    return gui, update
end

return MeterStack
