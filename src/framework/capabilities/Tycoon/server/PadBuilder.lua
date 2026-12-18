--!strict
-- Builds glowing purchase pads with BillboardGui price tags and updates
-- their visual state once owned.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blueprint = require(ReplicatedStorage.Framework.Capability.Tycoon.Blueprint)

local PadBuilder = {}

function PadBuilder.build(pad: Blueprint.Pad, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = `Pad_{pad.Id}`
    part.Size = Vector3.new(6, 0.8, 6)
    part.Position = Vector3.new(pad.Position[1], pad.Position[2], pad.Position[3])
    part.Color = Color3.fromRGB(pad.Color[1], pad.Color[2], pad.Color[3])
    part.Material = Enum.Material.Neon
    part.Anchored = true
    part.CanCollide = false
    part.Parent = parent

    local gui = Instance.new("BillboardGui")
    gui.Name = "PriceTag"
    gui.Size = UDim2.fromOffset(170, 62)
    gui.StudsOffset = Vector3.new(0, 4, 0)
    gui.AlwaysOnTop = true
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = Color3.fromRGB(255, 225, 95)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = `{pad.Name}\n{pad.Cost} Coins (+{pad.IncomePerSec}/s)`
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label

    return part
end

function PadBuilder.markOwned(part: Part?, pad: Blueprint.Pad)
    if not part then
        return
    end
    part.Transparency = 0.75
    local gui = part:FindFirstChild("PriceTag")
    local label = if gui then gui:FindFirstChild("Label") else nil
    if label and label:IsA("TextLabel") then
        label.Text = `{pad.Name}\nOWNED (+{pad.IncomePerSec}/s)`
        label.TextColor3 = Color3.fromRGB(120, 255, 160)
    end
end

return PadBuilder
