--!strict
local meshName = require(script.Parent.PetMesh)
local details = require(script.Parent.SpeciesTraits)
local v, rgb = Vector3.new, Color3.fromRGB
local white, dark = rgb(255, 251, 245), rgb(27, 20, 58)

return function(b: any, mutation: any?): Model
    local id = b.id
    local base = rgb(b.color[1], b.color[2], b.color[3])
    local accent = rgb(b.accent[1], b.accent[2], b.accent[3])
    local model = Instance.new("Model")
    model.Name = id
    local function shape(
        name: string,
        offset: Vector3,
        size: Vector3,
        col: Color3,
        tilt: number?,
        block: boolean?
    ): Part
        local p = Instance.new("Part")
        p.Shape = if block then Enum.PartType.Block else Enum.PartType.Ball
        p.Name, p.Size, p.Color, p.Material = name, size, col, Enum.Material.SmoothPlastic
        p.CFrame = CFrame.new(offset) * CFrame.Angles(0, 0, tilt or 0)
        p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
        p.Parent = model
        return p
    end
    local meshes = game.ReplicatedStorage:FindFirstChild("GameMeshes")
    local tpl = meshes and meshes:FindFirstChild(meshName(id))
    if tpl and tpl:IsA("Model") then
        local art = tpl:Clone()
        art:ScaleTo(art:GetScale() * 2.5 / art:GetExtentsSize().Magnitude * 1.6)
        art:PivotTo(CFrame.Angles(0, math.pi, 0))
        local pivot = shape("Pivot", v(0, 0, 0), v(0.1, 0.1, 0.1), dark)
        pivot.Transparency = 1
        model.PrimaryPart = pivot
        art.Parent = model
        for _, p in art:GetDescendants() do
            if p:IsA("BasePart") then
                p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
                p.Color = p.Color:Lerp(base, 0.22)
            end
        end
        if id == "glitch_cat" then
            for i = -1, 1 do
                shape("Glitch", v(1.05, i * 0.4, 0.65), v(0.92, 0.14, 0.28), accent, 0, true).Material =
                    Enum.Material.Neon
            end
        end
    else
        local frog = id == "oof_frog" or id == "omega_frog"
        local bot = id == "banana_bot"
        model.PrimaryPart = shape("Body", Vector3.zero, v(2.42, if frog then 1.65 else 2.24, 2.1), base)
        if bot then
            shape("Visor", v(0, 0.15, 0.78), v(2.14, 1.35, 0.72), dark)
        end
        for _, side in { -1, 1 } do
            local x = side * 0.51
            local y = if frog then 0.69 else 0.22
            local z = if bot then 1.14 else 0.89
            if id == "yeet_panda" then
                shape("Mask", v(x, y, 0.75), v(1, 1.17, 0.54), dark, side * 0.4)
            end
            if frog then
                shape("Brow", v(x, y, 0.51), v(1.12, 1.17, 1.13), base)
            end
            local eye = v(x, y, z)
            shape("Eye", eye, v(0.73, 0.82, 0.39), if bot then rgb(70, 248, 255) else white)
            shape("Pupil", eye + v(-side * 0.05, 0, 0.16), v(0.43, 0.58, 0.23), dark)
            shape("Glint", eye + v(-0.12, 0.13, 0.28), v(0.15, 0.16, 0.08), white)
            shape("Paw", v(side * 0.57, -0.93, 0.17), v(0.75, 0.49, 0.95), accent)
        end
        details(id, shape, base, accent)
    end
    if mutation and mutation.id ~= "normal" then
        local hl = Instance.new("Highlight")
        local c = mutation.color
        hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.Parent = rgb(c[1], c[2], c[3]), white, 0.78, model
    end
    return model
end
