--!strict
-- Individual ability slot button and cooldown overlay view construction.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Style = require(script.Parent.Style)
local Types = require(script.Parent.Types)

local SkillSlot = {}

local function makeLabel(
    parent: Instance,
    name: string,
    font: Enum.Font,
    textSize: number,
    color: Color3,
    text: string
): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = name
    label.BackgroundTransparency = 1
    label.Font = font
    label.TextSize = textSize
    label.TextColor3 = color
    label.Text = text
    label.Parent = parent
    return label
end

function SkillSlot.create(
    parent: Instance,
    index: number,
    id: Cooldown.AbilityId,
    theme: Theme.Spec,
    font: Enum.Font,
    radius: number
): Types.SlotView
    local def = Cooldown.ABILITIES[id]

    local btn = Instance.new("TextButton")
    btn.Name = `Skill_{id}`
    btn.LayoutOrder = index
    btn.Size = UDim2.fromOffset(64, 56)
    btn.BackgroundColor3 = Style.colour(theme.Surface)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.Selectable = true
    btn.ClipsDescendants = true
    btn.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = btn

    if theme.StrokeThickness > 0 or theme.Style == "Cyber" or theme.Style == "Ornate" then
        local stroke = Instance.new("UIStroke")
        stroke.Color = Style.colour(theme.Accent)
        stroke.Thickness = if theme.StrokeThickness > 0 then theme.StrokeThickness else 1
        stroke.Transparency = 0.2
        stroke.Parent = btn
    end

    local keyLabel = makeLabel(btn, "Key", font, 11, Style.colour(theme.Accent), def.KeyHint)
    keyLabel.Position = UDim2.fromOffset(4, 4)
    keyLabel.Size = UDim2.new(1, -8, 0, 14)
    keyLabel.TextXAlignment = Enum.TextXAlignment.Left

    local nameLabel = makeLabel(btn, "Name", font, 14, Style.colour(theme.Text), def.Label)
    nameLabel.Position = UDim2.fromOffset(4, 20)
    nameLabel.Size = UDim2.new(1, -8, 0, 28)

    local overlay = Instance.new("Frame")
    overlay.Name = "CooldownOverlay"
    overlay.AnchorPoint = Vector2.new(0, 1)
    overlay.Position = UDim2.fromScale(0, 1)
    overlay.Size = UDim2.fromScale(1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.35
    overlay.BorderSizePixel = 0
    overlay.Visible = false
    overlay.ZIndex = 2
    overlay.Parent = btn

    local cdLabel = makeLabel(btn, "CooldownText", font, 16, Style.colour(theme.Text), "")
    cdLabel.Size = UDim2.fromScale(1, 1)
    cdLabel.Visible = false
    cdLabel.ZIndex = 3

    return {
        id = id,
        button = btn,
        overlay = overlay,
        cdLabel = cdLabel,
    }
end

return SkillSlot
