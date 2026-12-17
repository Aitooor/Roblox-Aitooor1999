--!strict
-- Reusable arena fixtures: braziers and articulated pillars.

local Parts = require(script.Parent.Parts)
local newPart = Parts.newPart

local Fixtures = {}

local function addBrazier(
    folder: Folder,
    prefix: string,
    x: number,
    topY: number,
    z: number,
    baseColor: Color3,
    emberColor: Color3,
    fireColor: Color3,
    lightColor: Color3
)
    newPart(
        folder,
        `{prefix}Base`,
        Vector3.new(3.2, 3.5, 3.2),
        Vector3.new(x, topY + 1.75, z),
        baseColor,
        Enum.Material.Slate
    )
    newPart(
        folder,
        `{prefix}Rim`,
        Vector3.new(3.8, 0.7, 3.8),
        Vector3.new(x, topY + 3.65, z),
        baseColor,
        Enum.Material.Metal
    )
    local ember = newPart(
        folder,
        `{prefix}Fire`,
        Vector3.new(2.2, 0.9, 2.2),
        Vector3.new(x, topY + 4.0, z),
        emberColor,
        Enum.Material.Neon
    )
    local fire = Instance.new("Fire")
    fire.Heat = 6
    fire.Size = 4
    fire.Color = fireColor
    fire.SecondaryColor = Color3.fromRGB(255, 225, 130)
    fire.Parent = ember

    local light = Instance.new("PointLight")
    light.Color = lightColor
    light.Range = 38
    light.Brightness = 2.2
    light.Parent = ember
end

local function addArticulatedPillar(
    folder: Folder,
    prefix: string,
    x: number,
    topY: number,
    z: number,
    stoneColor: Color3,
    trimColor: Color3,
    glowColor: Color3,
    material: Enum.Material
)
    -- Wide base
    newPart(folder, `{prefix}Base`, Vector3.new(7.0, 1.8, 7.0), Vector3.new(x, topY + 0.9, z), trimColor, material)
    -- Shaft
    newPart(folder, `{prefix}Shaft`, Vector3.new(4.8, 9.2, 4.8), Vector3.new(x, topY + 6.4, z), stoneColor, material)
    -- Glowing rune band
    local band = newPart(
        folder,
        `{prefix}Band`,
        Vector3.new(5.2, 0.9, 5.2),
        Vector3.new(x, topY + 4.4, z),
        glowColor,
        Enum.Material.Neon
    )
    band.CanCollide = false
    -- Capital
    newPart(folder, `{prefix}Capital`, Vector3.new(6.6, 1.6, 6.6), Vector3.new(x, topY + 11.8, z), trimColor, material)
end

Fixtures.addBrazier = addBrazier
Fixtures.addArticulatedPillar = addArticulatedPillar

return Fixtures
