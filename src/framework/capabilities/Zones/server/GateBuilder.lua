--!strict
-- GateBuilder: constructs physical gate barrier parts, BillboardGui price tags,
-- and optional AssetKit portal visuals in Workspace.Zones.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gates = require(ReplicatedStorage.Framework.Capability.Zones.Gates)

local GateBuilder = {}

local function hasModelKey(config: any, key: string): boolean
    if type(config) ~= "table" or type(config.AssetKit) ~= "table" or type(config.AssetKit.Models) ~= "table" then
        return false
    end
    return config.AssetKit.Models[key] ~= nil
end

function GateBuilder.buildPart(gate: Gates.Gate, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = `Gate_{gate.Id}`
    part.Size = Vector3.new(gate.Size[1], gate.Size[2], gate.Size[3])
    part.Position = Vector3.new(gate.Position[1], gate.Position[2], gate.Position[3])
    part.Color = Color3.fromRGB(gate.Color[1], gate.Color[2], gate.Color[3])
    part.Material = Enum.Material.ForceField
    part.Transparency = 0.45
    part.Anchored = true
    part.CanCollide = true
    part.Parent = parent

    local gui = Instance.new("BillboardGui")
    gui.Name = "PriceTag"
    gui.Size = UDim2.fromOffset(180, 64)
    gui.StudsOffset = Vector3.new(0, gate.Size[2] * 0.5 + 3, 0)
    gui.AlwaysOnTop = true
    gui.Parent = part

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    label.BackgroundTransparency = 0.2
    label.TextColor3 = Color3.fromRGB(255, 220, 90)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Text = `{gate.Name}\n{gate.Cost} Coins`
    label.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = label

    return part
end

function GateBuilder.spawnPortals(ctx: any, api: any)
    local assetKit = ctx.get("AssetKit")
    if type(assetKit) ~= "table" or type(assetKit.spawn) ~= "function" then
        return
    end
    if not hasModelKey(ctx.Config, "Portal") then
        return
    end
    for _, gate in ipairs(api.gates) do
        local cf = CFrame.new(gate.Position[1], gate.Position[2], gate.Position[3])
        local portal = assetKit.spawn("Portal", cf, api.folder)
        if portal ~= nil and api.partsById[gate.Id] then
            api.partsById[gate.Id].Transparency = 1
        end
    end
end

return GateBuilder
