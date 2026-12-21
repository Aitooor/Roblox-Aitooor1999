--!strict
-- Expressive face, rarity halo ring, and rarity-tier headgear for Brainrot creatures.

local rgb = Color3.fromRGB
local RARITY_GLOW: { [string]: Color3 } = {
    Common = rgb(130, 232, 168),
    Rare = rgb(82, 212, 255),
    Epic = rgb(196, 118, 255),
    Mythic = rgb(255, 206, 62),
    Secret = rgb(255, 76, 178),
}

local function fromList(c: { number }): Color3
    return rgb(c[1], c[2], c[3])
end

return function(body: Part, b: any, mut: any)
    local accent = fromList(b.accent)
    local glow = RARITY_GLOW[b.rarity] or rgb(188, 136, 255)
    local dark = rgb(28, 18, 57)
    local v = Vector3.new

    local function part(name: string, off: Vector3, size: Vector3, color: Color3, mat: Enum.Material?): Part
        local p = Instance.new("Part")
        p.Name, p.Shape = name, Enum.PartType.Ball
        p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
        p.Size, p.Position, p.Color = size, body.Position + off, color
        p.Material = mat or Enum.Material.SmoothPlastic
        p.Parent = body
        return p
    end

    local halo = part("RarityHalo", v(0, -1.25, 0), v(0.16, 3.1, 3.1), glow, Enum.Material.Neon)
    halo.Shape, halo.Orientation = Enum.PartType.Cylinder, v(0, 0, 90)

    for _, side in { -1, 1 } do
        local eye = v(side * 0.46, 0.28, -1)
        part("Eye", eye, v(0.84, 0.9, 0.76), Color3.new(1, 1, 1))
        part("Pupil", eye + v(-side * 0.07, 0, -0.34), v(0.45, 0.58, 0.24), dark)
        part("Spark", eye + v(-0.09, 0.14, -0.45), v(0.16, 0.16, 0.08), Color3.new(1, 1, 1), Enum.Material.Neon)
        part("Cheek", v(side * 0.72, -0.16, -0.88), v(0.32, 0.2, 0.16), rgb(255, 136, 196))
        part("Boot", v(side * 0.57, -1, -0.22), v(0.85, 0.55, 1.1), accent)
        part("Wing", v(side * 1.14, -0.15, 0), v(0.48, 0.85, 0.8), accent)
    end
    part("Snout", v(0, -0.32, -1.12), v(0.7, 0.36, 0.51), accent)

    local rarity = b.rarity
    if rarity == "Secret" or rarity == "Mythic" then
        local crown = part("Crown", v(0, 1.25, 0), v(0.48, 1.5, 1.5), glow, Enum.Material.Neon)
        crown.Shape, crown.Orientation = Enum.PartType.Cylinder, v(0, 0, 90)
        part("CrownGem", v(0, 1.55, -0.5), v(0.38, 0.38, 0.38), rgb(82, 232, 255), Enum.Material.Neon)
        if rarity == "Secret" then
            local ring = part("UpperHalo", v(0, 1.95, 0), v(0.14, 2.1, 2.1), rgb(82, 255, 224), Enum.Material.Neon)
            ring.Shape, ring.Orientation = Enum.PartType.Cylinder, v(0, 0, 90)
        end
    elseif rarity == "Epic" then
        for _, side in { -1, 1 } do
            part("Antenna", v(side * 0.45, 1.35, 0), v(0.16, 0.9, 0.16), dark)
            part("AntennaOrb", v(side * 0.48, 1.85, 0), v(0.38, 0.38, 0.38), glow, Enum.Material.Neon)
        end
    elseif rarity == "Rare" then
        for _, side in { -1, 1 } do
            part("Ear", v(side * 0.64, 1.05, 0), v(0.48, 1.45, 0.48), accent)
        end
    else
        part("Beanie", v(0, 1.2, 0), v(1.4, 0.78, 1.4), accent)
        part("Pom", v(0, 1.66, 0), v(0.44, 0.44, 0.44), glow, Enum.Material.Neon)
    end

    if mut.id ~= "normal" or rarity == "Secret" then
        local stars = Instance.new("Sparkles")
        stars.SparkleColor = if mut.id ~= "normal" then fromList(mut.color) else glow
        stars.Parent = body
    end
end
