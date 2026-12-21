--!strict
-- Builds the physical Giant Egg nest model on a player plot.

local ServerStorage = game:GetService("ServerStorage")
local AnchorUtil = require(script.Parent.AnchorUtil)

export type NestView = {
    prompt: ProximityPrompt,
    model: Model,
    egg: Instance,
    lbl: TextLabel,
    hl: Highlight,
    light: PointLight,
    ring: BasePart,
}

return function(folder: Folder, origin: Vector3): NestView
    local base = origin + Vector3.new(-10, 0, -9)
    local pos = Vector3.new(base.X, AnchorUtil.surfaceY(base.X, base.Z, origin.Y), base.Z)
    local m = Instance.new("Model")
    m.Name, m.Parent = "GiantEggNest", folder
    local ring = Instance.new("Part")
    ring.Name, ring.Shape, ring.Size, ring.Anchored =
        "NestRing", Enum.PartType.Cylinder, Vector3.new(0.4, 8.2, 8.2), true
    ring.CFrame, ring.Color, ring.Material =
        CFrame.new(pos + Vector3.new(0, 0.25, 0)) * CFrame.Angles(0, 0, math.pi / 2),
        Color3.fromRGB(186, 98, 255),
        Enum.Material.Neon
    ring.CanCollide, ring.Parent = false, m
    local pal = ServerStorage:FindFirstChild("MapPalette")
    local tpl = (pal and pal:FindFirstChild("HeroGiantEgg"))
        or game.ReplicatedStorage:FindFirstChild("BrainrotEgg", true)
    local egg: Instance
    if tpl and tpl:IsA("Model") then
        local c = tpl:Clone()
        c:ScaleTo(0.85)
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored, d.CanCollide = true, false
            end
        end
        c:PivotTo(CFrame.new(pos + Vector3.new(0, 3.2, 0)))
        c.Parent, egg = m, c
    else
        local ep = Instance.new("Part")
        ep.Shape, ep.Size, ep.Anchored, ep.CanCollide = Enum.PartType.Ball, Vector3.new(3.2, 4.2, 3.2), true, false
        ep.CFrame, ep.Material, ep.Parent = CFrame.new(pos + Vector3.new(0, 2.4, 0)), Enum.Material.SmoothPlastic, m
        egg = ep
    end
    local hl = Instance.new("Highlight")
    hl.FillTransparency, hl.OutlineColor, hl.Parent = 0.65, Color3.new(1, 1, 1), egg
    local light = Instance.new("PointLight")
    light.Brightness, light.Range, light.Parent = 2.4, 18, ring
    local bb = Instance.new("BillboardGui")
    bb.AlwaysOnTop = true
    bb.Size, bb.StudsOffset, bb.MaxDistance, bb.Parent = UDim2.fromOffset(174, 42), Vector3.new(0, 7.5, 0), 36, ring
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), Color3.fromRGB(22, 16, 48), 0.14
    lbl.Font, lbl.TextScaled, lbl.TextStrokeTransparency, lbl.Parent = Enum.Font.GothamBlack, true, 0.25, bb
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 10)
    local pr = Instance.new("ProximityPrompt")
    pr.RequiresLineOfSight = false
    pr.ActionText, pr.ObjectText = "ALIMENTAR HUEVO", "Huevo Gigante"
    pr.KeyboardKeyCode, pr.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
    pr.MaxActivationDistance, pr.HoldDuration, pr.Parent = 14, 0, ring
    return { model = m, egg = egg, lbl = lbl, hl = hl, light = light, ring = ring, prompt = pr }
end
