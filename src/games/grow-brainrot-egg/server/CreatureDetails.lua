--!strict
local function rgb(c: { number }): Color3
    return Color3.fromRGB(c[1], c[2], c[3])
end
return function(body: Part, b: any, mut: any)
    local accent = rgb(b.accent)
    local dark = Color3.fromRGB(28, 18, 57)
    local function part(name: string, offset: Vector3, size: Vector3, color: Color3): Part
        local detail = Instance.new("Part")
        detail.Name = name
        detail.Shape = Enum.PartType.Ball
        detail.Anchored = true
        detail.CanCollide = false
        detail.CanTouch = false
        detail.CanQuery = false
        detail.Size = size
        detail.Position = body.Position + offset
        detail.Color = color
        detail.Parent = body
        return detail
    end
    local v = Vector3.new
    for _, side in { -1, 1 } do
        local eye = v(side * 0.46, 0.28, -1)
        part("Eye", eye, v(0.84, 0.9, 0.76), Color3.new(1, 1, 1))
        part("Pupil", eye + v(-side * 0.07, 0, -0.34), v(0.45, 0.58, 0.24), dark)
        part("Spark", eye + v(-0.09, 0.14, -0.45), v(0.15, 0.15, 0.08), Color3.new(1, 1, 1))
        part("Boot", v(side * 0.57, -1, -0.22), v(0.85, 0.55, 1.1), accent)
        part("Wing", v(side * 1.14, -0.15, 0), v(0.48, 0.85, 0.8), accent)
    end
    part("Snout", v(0, -0.32, -1.12), v(0.7, 0.36, 0.51), accent)
    local variant = #b.id % 3
    if variant == 0 then
        part("Brim", v(0, 1.04, 0), v(2.2, 0.19, 2.2), dark)
        part("Beanie", v(0, 1.23, 0), v(1.45, 0.86, 1.45), accent)
        part("Pom", v(0, 1.72, 0), v(0.44, 0.44, 0.44), body.Color)
    elseif variant == 1 then
        for _, side in { -1, 1 } do
            part("Ear", v(side * 0.64, 1, 0), v(0.49, 1.55, 0.5), accent)
        end
    else
        part("Visor", v(0, 0.96, -0.75), v(2, 0.18, 1.75), accent)
    end
    if mut.id ~= "normal" then
        local stars = Instance.new("Sparkles")
        stars.SparkleColor = rgb(mut.color)
        stars.Parent = body
    end
end
