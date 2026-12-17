--!strict
-- Cyber arena style.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Parts = require(script.Parent.Parts)
local newPart, newDecorPart = Parts.newPart, Parts.newDecorPart
local addPerimeterRing = Parts.addPerimeterRing
local buildPillars = require(script.Parent.CyberPillars)

local function buildCyberArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local deckColor = Color3.fromRGB(18, 22, 38)
    local frameColor = Color3.fromRGB(32, 40, 62)
    local cyanColor = Color3.fromRGB(0, 225, 255)

    -- Dark tech platform
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        deckColor,
        Enum.Material.SmoothPlastic
    )

    -- Glowing cyan grid trim
    addPerimeterRing(folder, "CyberRim", r - 1.5, topY, 1.2, cyanColor, Enum.Material.Neon)
    local gridStep = math.max(16, math.floor(r / 2.5))
    local gridIndex = 0
    for offset = -gridStep, gridStep, gridStep do
        gridIndex += 1
        newDecorPart(
            folder,
            `GridLineX{gridIndex}`,
            Vector3.new(r * 1.92, 0.06, 0.55),
            CFrame.new(0, topY + 0.03, offset),
            cyanColor,
            Enum.Material.Neon,
            false
        )
        newDecorPart(
            folder,
            `GridLineZ{gridIndex}`,
            Vector3.new(0.55, 0.06, r * 1.92),
            CFrame.new(offset, topY + 0.03, 0),
            cyanColor,
            Enum.Material.Neon,
            false
        )
    end

    -- Translucent holographic perimeter barriers
    local barrierHeight = 12
    local span = r * 2 + 2
    local barriers = {
        { Vector3.new(span, barrierHeight, 0.8), Vector3.new(0, topY + barrierHeight / 2, -r - 0.4) },
        { Vector3.new(span, barrierHeight, 0.8), Vector3.new(0, topY + barrierHeight / 2, r + 0.4) },
        { Vector3.new(0.8, barrierHeight, r * 2), Vector3.new(-r - 0.4, topY + barrierHeight / 2, 0) },
        { Vector3.new(0.8, barrierHeight, r * 2), Vector3.new(r + 0.4, topY + barrierHeight / 2, 0) },
    }
    for i, b in ipairs(barriers) do
        local holo = newPart(folder, `HoloBarrier{i}`, b[1], b[2], cyanColor, Enum.Material.ForceField)
        holo.Transparency = 0.7
    end

    buildPillars(folder, r, topY, deckColor, frameColor, cyanColor)
end

return buildCyberArena
