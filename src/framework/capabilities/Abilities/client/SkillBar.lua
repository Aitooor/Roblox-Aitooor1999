--!strict
-- Builds the bottom-left ScreenGui and compact skill bar container.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local SkillSlot = require(script.Parent.SkillSlot)
local Style = require(script.Parent.Style)
local Types = require(script.Parent.Types)

local SkillBar = {}

function SkillBar.build(theme: Theme.Spec): (ScreenGui, { [Cooldown.AbilityId]: Types.SlotView })
    local player = Players.LocalPlayer
    local gui = Instance.new("ScreenGui")
    gui.Name = "AbilitiesBar"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = player:WaitForChild("PlayerGui")

    local container = Instance.new("Frame")
    container.Name = "SkillBar"
    container.AnchorPoint = Vector2.new(0, 1)
    container.Position = UDim2.new(0, 24, 1, -24)
    container.AutomaticSize = Enum.AutomaticSize.XY
    container.Size = UDim2.fromOffset(0, 56)
    container.BackgroundTransparency = 1
    container.Parent = gui

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, math.max(6, theme.Spacing))
    layout.Parent = container

    local font = Style.fontEnum(theme.Font)
    local radius = if theme.Style == "Cyber" then 0 else math.max(4, theme.Corner)
    local slots: { [Cooldown.AbilityId]: Types.SlotView } = {}

    for index, id in ipairs(Cooldown.ORDER) do
        slots[id] = SkillSlot.create(container, index, id, theme, font, radius)
    end

    return gui, slots
end

return SkillBar
