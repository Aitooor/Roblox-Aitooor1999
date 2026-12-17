--!strict
-- Dungeon arena: braziers, cover pillars and props.

local Parts = require(script.Parent.Parts)
local newDecorPart = Parts.newDecorPart
local Fixtures = require(script.Parent.Fixtures)
local addBrazier, addArticulatedPillar = Fixtures.addBrazier, Fixtures.addArticulatedPillar

local function buildDecor(
    folder: Folder,
    r: number,
    topY: number,
    wallColor: Color3,
    trimColor: Color3,
    accentColor: Color3
)
    local brazierRing = r - 4
    for i = 0, 7 do
        local angle = (i / 8) * math.pi * 2
        local bx = math.cos(angle) * brazierRing
        local bz = math.sin(angle) * brazierRing
        addBrazier(
            folder,
            `Brazier{i}`,
            bx,
            topY,
            bz,
            trimColor,
            accentColor,
            Color3.fromRGB(255, 130, 60),
            Color3.fromRGB(255, 155, 95)
        )
    end

    -- 4 symmetrical articulated cover pillars (wide base + shaft + glowing rune band + capital).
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
            `Pillar{i}`,
            pos[1],
            topY,
            pos[2],
            wallColor,
            trimColor,
            accentColor,
            Enum.Material.Slate
        )
    end

    -- Decorative perimeter props (crates & crystals) clear of the center.
    local propRing = r - 6.5
    local crateColor = Color3.fromRGB(118, 82, 52)
    local crystalColor = Color3.fromRGB(148, 92, 255)
    for i = 0, 3 do
        local angle = (i / 4) * math.pi * 2 + math.pi / 8
        local px = math.cos(angle) * propRing
        local pz = math.sin(angle) * propRing
        newDecorPart(
            folder,
            `Crate{i}A`,
            Vector3.new(3.2, 3.2, 3.2),
            CFrame.new(px, topY + 1.6, pz) * CFrame.Angles(0, angle, 0),
            crateColor,
            Enum.Material.WoodPlanks,
            true
        )
        newDecorPart(
            folder,
            `Crate{i}B`,
            Vector3.new(2.2, 2.2, 2.2),
            CFrame.new(px, topY + 4.3, pz) * CFrame.Angles(0, angle + 0.4, 0),
            crateColor,
            Enum.Material.WoodPlanks,
            true
        )

        local cAngle = angle + math.pi / 4
        local cx = math.cos(cAngle) * propRing
        local cz = math.sin(cAngle) * propRing
        newDecorPart(
            folder,
            `Crystal{i}`,
            Vector3.new(2.0, 5.2, 2.0),
            CFrame.new(cx, topY + 2.4, cz) * CFrame.Angles(0.18, cAngle, -0.15),
            crystalColor,
            Enum.Material.Neon,
            false
        )
    end
end

return buildDecor
