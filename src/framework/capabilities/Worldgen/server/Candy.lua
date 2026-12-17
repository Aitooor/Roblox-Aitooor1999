--!strict
-- Candy arena style.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Parts = require(script.Parent.Parts)
local newPart, newDecorPart = Parts.newPart, Parts.newDecorPart
local buildFence = require(script.Parent.CandyFence)

local function buildCandyArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local pastelGrass = Color3.fromRGB(134, 224, 154)
    local stonePath = Color3.fromRGB(240, 226, 208)
    local fenceWhite = Color3.fromRGB(248, 248, 252)
    local trunkColor = Color3.fromRGB(186, 128, 96)
    local canopyPalette = {
        Color3.fromRGB(255, 148, 198),
        Color3.fromRGB(132, 232, 214),
        Color3.fromRGB(255, 210, 128),
    }

    -- Bright pastel terrain
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        pastelGrass,
        Enum.Material.SmoothPlastic
    )

    -- Stone paths (cross walkways + central plaza circle)
    newDecorPart(
        folder,
        "StonePathX",
        Vector3.new(r * 1.9, 0.08, 9),
        CFrame.new(0, topY + 0.04, 0),
        stonePath,
        Enum.Material.Cobblestone,
        false
    )
    newDecorPart(
        folder,
        "StonePathZ",
        Vector3.new(9, 0.08, r * 1.9),
        CFrame.new(0, topY + 0.04, 0),
        stonePath,
        Enum.Material.Cobblestone,
        false
    )
    local plaza = Instance.new("Part")
    plaza.Name = "CandyPlaza"
    plaza.Shape = Enum.PartType.Cylinder
    plaza.Anchored = true
    plaza.CanCollide = false
    plaza.Size = Vector3.new(0.1, 18, 18)
    plaza.CFrame = CFrame.new(0, topY + 0.05, 0) * CFrame.Angles(0, 0, math.rad(90))
    plaza.Material = Enum.Material.Cobblestone
    plaza.Color = stonePath
    plaza.Parent = folder

    buildFence(folder, r, topY, fenceWhite)

    -- Stylized round-top trees around the perimeter
    local treeRing = r - 7
    for i = 0, 7 do
        local angle = (i / 8) * math.pi * 2 + math.pi / 8
        local tx = math.cos(angle) * treeRing
        local tz = math.sin(angle) * treeRing
        newPart(
            folder,
            `CandyTrunk{i}`,
            Vector3.new(2.2, 8, 2.2),
            Vector3.new(tx, topY + 4, tz),
            trunkColor,
            Enum.Material.SmoothPlastic
        )
        local top = Instance.new("Part")
        top.Name = `CandyTop{i}`
        top.Shape = Enum.PartType.Ball
        top.Anchored = true
        top.Size = Vector3.new(9, 9, 9)
        top.Position = Vector3.new(tx, topY + 10.5, tz)
        top.Color = canopyPalette[(i % #canopyPalette) + 1]
        top.Material = Enum.Material.SmoothPlastic
        top.TopSurface = Enum.SurfaceType.Smooth
        top.BottomSurface = Enum.SurfaceType.Smooth
        top.Parent = folder
    end
end

return buildCandyArena
