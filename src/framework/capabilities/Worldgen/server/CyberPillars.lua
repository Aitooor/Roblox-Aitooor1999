--!strict
-- Cyber arena: energy pillars with glowing cores.

local Parts = require(script.Parent.Parts)
local newPart = Parts.newPart
local Fixtures = require(script.Parent.Fixtures)

local function buildPillars(
    folder: Folder,
    r: number,
    topY: number,
    deckColor: Color3,
    frameColor: Color3,
    cyanColor: Color3
)
    local addArticulatedPillar = Fixtures.addArticulatedPillar
    local pillarOffset = math.max(14, math.floor(r * 0.42))
    local offsets = {
        { pillarOffset, pillarOffset },
        { -pillarOffset, pillarOffset },
        { pillarOffset, -pillarOffset },
        { -pillarOffset, -pillarOffset },
    }
    for i, pos in ipairs(offsets) do
        addArticulatedPillar(
            folder,
            `EnergyPillar{i}`,
            pos[1],
            topY,
            pos[2],
            deckColor,
            frameColor,
            cyanColor,
            Enum.Material.Metal
        )
        local core = newPart(
            folder,
            `EnergyCore{i}`,
            Vector3.new(2.4, 9.6, 2.4),
            Vector3.new(pos[1], topY + 6.4, pos[2]),
            cyanColor,
            Enum.Material.Neon
        )
        core.CanCollide = false
        local light = Instance.new("PointLight")
        light.Color = cyanColor
        light.Range = 30
        light.Brightness = 1.8
        light.Parent = core
    end
end

return buildPillars
