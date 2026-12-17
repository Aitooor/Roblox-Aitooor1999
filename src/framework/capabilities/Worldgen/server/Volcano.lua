--!strict
-- Volcano arena style.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Parts = require(script.Parent.Parts)
local newPart, newDecorPart = Parts.newPart, Parts.newDecorPart
local Fixtures = require(script.Parent.Fixtures)
local addPerimeterRing = Parts.addPerimeterRing
local addBrazier, addArticulatedPillar = Fixtures.addBrazier, Fixtures.addArticulatedPillar

local function buildVolcanoArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local basaltColor = Color3.fromRGB(34, 30, 32)
    local obsidianColor = Color3.fromRGB(20, 16, 24)
    local lavaColor = Color3.fromRGB(255, 92, 24)

    -- Dark basalt arena
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        basaltColor,
        Enum.Material.Slate
    )

    -- Glowing lava trim strips
    addPerimeterRing(folder, "LavaRim", r - 2, topY, 2.2, lavaColor, Enum.Material.Neon)
    newDecorPart(
        folder,
        "LavaFissureA",
        Vector3.new(r * 1.4, 0.08, 1.2),
        CFrame.new(0, topY + 0.04, 0) * CFrame.Angles(0, math.rad(45), 0),
        lavaColor,
        Enum.Material.Neon,
        false
    )
    newDecorPart(
        folder,
        "LavaFissureB",
        Vector3.new(r * 1.4, 0.08, 1.2),
        CFrame.new(0, topY + 0.04, 0) * CFrame.Angles(0, math.rad(-45), 0),
        lavaColor,
        Enum.Material.Neon,
        false
    )

    -- 4 obsidian pillars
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
            `ObsidianPillar{i}`,
            pos[1],
            topY,
            pos[2],
            obsidianColor,
            basaltColor,
            lavaColor,
            Enum.Material.Slate
        )
    end

    -- 8 ember braziers
    local brazierRing = r - 4.5
    for i = 0, 7 do
        local angle = (i / 8) * math.pi * 2
        local bx = math.cos(angle) * brazierRing
        local bz = math.sin(angle) * brazierRing
        addBrazier(
            folder,
            `EmberBrazier{i}`,
            bx,
            topY,
            bz,
            obsidianColor,
            lavaColor,
            Color3.fromRGB(255, 95, 20),
            Color3.fromRGB(255, 130, 50)
        )
    end
end

return buildVolcanoArena
