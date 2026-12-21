--!strict
-- Stylized 3D pickaxe mesh builder for the player's equipped tool tier.

local PickaxeMesh = {}

local TOOL_COLORS: { [string]: Color3 } = {
    wood_bat = Color3.fromRGB(168, 118, 72),
    stone_mallet = Color3.fromRGB(158, 168, 184),
    crystal_pick = Color3.fromRGB(82, 232, 255),
    gold_breaker = Color3.fromRGB(255, 206, 56),
    neon_hammer = Color3.fromRGB(92, 255, 168),
    rainbow_smasher = Color3.fromRGB(255, 108, 212),
    galaxy_blade = Color3.fromRGB(182, 112, 255),
    glitch_crusher = Color3.fromRGB(255, 68, 152),
}

local function makePart(parent: Instance, name: string, sz: Vector3, c: Color3, mat: Enum.Material): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.Color, p.Material = name, sz, c, mat
    p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
    p.Parent = parent
    return p
end

local function weldPart(a: BasePart, b: BasePart, c0: CFrame): Weld
    local w = Instance.new("Weld")
    w.Part0, w.Part1, w.C0, w.Parent = a, b, c0, b
    return w
end

function PickaxeMesh.attach(char: Model, toolId: string, enchanted: boolean, restC0: CFrame): Weld?
    local old = char:FindFirstChild("EquippedPickaxe3D")
    if old then
        old:Destroy()
    end
    local hand = (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")) :: BasePart?
    if not hand then
        return nil
    end
    local model = Instance.new("Model")
    model.Name, model.Parent = "EquippedPickaxe3D", char
    local col = TOOL_COLORS[toolId] or TOOL_COLORS.crystal_pick
    local tipCol = col:Lerp(Color3.new(1, 1, 1), 0.3)
    local handle =
        makePart(model, "Handle", Vector3.new(0.26, 2.8, 0.26), Color3.fromRGB(58, 42, 82), Enum.Material.SmoothPlastic)
    local head = makePart(model, "Head", Vector3.new(1.85, 0.42, 0.42), col, Enum.Material.Neon)
    local tipL = makePart(model, "TipL", Vector3.new(0.42, 0.34, 0.34), tipCol, Enum.Material.Neon)
    local tipR = makePart(model, "TipR", Vector3.new(0.42, 0.34, 0.34), tipCol, Enum.Material.Neon)
    local mainWeld = weldPart(hand, handle, restC0)
    weldPart(handle, head, CFrame.new(0, 1.32, 0))
    weldPart(head, tipL, CFrame.new(-0.98, -0.14, 0) * CFrame.Angles(0, 0, math.rad(28)))
    weldPart(head, tipR, CFrame.new(0.98, -0.14, 0) * CFrame.Angles(0, 0, math.rad(-28)))
    if enchanted then
        local sp = Instance.new("Sparkles")
        sp.SparkleColor, sp.Parent = col, head
    end
    return mainWeld
end

return PickaxeMesh
