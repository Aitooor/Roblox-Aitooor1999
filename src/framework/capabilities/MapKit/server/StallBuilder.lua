--!strict
-- StallBuilder: creates reusable stylized market stalls with striped canopy, neon trim, and floating sign.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PrefabSpec = require(ReplicatedStorage.Framework.Capability.MapKit.PrefabSpec)
local GroundPlacement = require(ServerScriptService.Framework.Capability.AssetKit.GroundPlacement)

local StallBuilder = {}

local function part(name: string, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material, parent: Instance): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame = name, size, cf
    p.Anchored, p.CanCollide = true, false
    p.Material, p.Color = mat, color
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function makeSign(parent: BasePart, title: string, accent: Color3)
    local bb = Instance.new("BillboardGui")
    bb.Name, bb.Size, bb.StudsOffset, bb.MaxDistance =
        "StallTitle", UDim2.fromOffset(220, 48), Vector3.new(0, 2.6, 0), 85
    bb.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size, label.BackgroundTransparency, label.BorderSizePixel = UDim2.fromScale(1, 1), 0.12, 0
    label.BackgroundColor3, label.TextColor3 = Color3.fromRGB(22, 18, 52), Color3.fromRGB(255, 255, 255)
    label.Font, label.TextSize, label.Text = Enum.Font.GothamBlack, 20, title
    label.Parent = bb

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0.45, 0)
    corner.Parent = label
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness = accent, 3
    stroke.Parent = label
end

function StallBuilder.build(spec: PrefabSpec.StallSpec, parent: Instance): Model
    local accent = Color3.fromHex(spec.accentHex)
    local model = Instance.new("Model")
    model.Name = `MapKitStall_{spec.id}`

    local w, d, postH = spec.width, spec.depth, 8.2
    local wood, cream = Color3.fromRGB(132, 84, 52), Color3.fromRGB(255, 248, 232)

    local floor = part("Deck", Vector3.new(w, 0.45, d), CFrame.new(0, 0.22, 0), wood, Enum.Material.WoodPlanks, model)
    floor.CanCollide = true
    part("DeckGlow", Vector3.new(w + 0.35, 0.2, d + 0.35), CFrame.new(0, 0.08, 0), accent, Enum.Material.Neon, model)

    local postX, postZ = w * 0.5 - 0.55, d * 0.5 - 0.55
    for _, sx in { -1, 1 } do
        for _, sz in { -1, 1 } do
            local cf = CFrame.new(sx * postX, postH * 0.5, sz * postZ)
            part("Post", Vector3.new(0.6, postH, 0.6), cf, wood, Enum.Material.Wood, model)
        end
    end

    local sw = (w + 1.0) / 5
    for i = 1, 5 do
        local cx = -(w + 1.0) * 0.5 + sw * (i - 0.5)
        local c = if i % 2 == 1 then accent else cream
        local cf = CFrame.new(cx, postH + 0.5, 0) * CFrame.Angles(math.rad(-10), 0, 0)
        part(`Stripe_{i}`, Vector3.new(sw, 0.55, d + 1.6), cf, c, Enum.Material.SmoothPlastic, model)
    end

    local hcf = CFrame.new(0, postH + 0.85, d * 0.5 + 0.7)
    local header = part("HeaderBeam", Vector3.new(w + 1.2, 0.4, 0.4), hcf, accent, Enum.Material.Neon, model)
    makeSign(header, spec.title, accent)

    model.PrimaryPart = floor
    model.Parent = parent
    GroundPlacement.placeOnGround(model, spec.x, spec.z, spec.yawDeg, 0)
    return model
end

return StallBuilder
