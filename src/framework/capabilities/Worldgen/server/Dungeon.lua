--!strict
-- Dungeon arena style.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Layout = require(ReplicatedStorage.Framework.Capability.Worldgen.Layout)
local Parts = require(script.Parent.Parts)
local newPart, newDecorPart = Parts.newPart, Parts.newDecorPart
local addPerimeterRing = Parts.addPerimeterRing
local buildKeep = require(script.Parent.DungeonKeep)
local buildDecor = require(script.Parent.DungeonDecor)

local function buildDungeonArena(folder: Folder, area: Layout.Area, topY: number)
    local r = area.Central.Radius
    local floorColor = Color3.fromRGB(44, 42, 54)
    local slateColor = Color3.fromRGB(58, 55, 70)
    local trimColor = Color3.fromRGB(76, 66, 88)
    local wallColor = Color3.fromRGB(36, 34, 46)
    local accentColor = Color3.fromRGB(255, 110, 72)

    -- Contrasting cobblestone outer floor + inlaid slate inner arena + stone border ring.
    newPart(
        folder,
        "Central",
        Vector3.new(r * 2, area.Central.Height, r * 2),
        Vector3.new(0, topY - area.Central.Height / 2, 0),
        floorColor,
        Enum.Material.Cobblestone
    )
    local innerSpan = math.max(16, r * 1.35)
    newDecorPart(
        folder,
        "InnerSlateFloor",
        Vector3.new(innerSpan, 0.06, innerSpan),
        CFrame.new(0, topY + 0.03, 0),
        slateColor,
        Enum.Material.Slate,
        false
    )
    addPerimeterRing(folder, "StoneBorder", r - 1.8, topY, 2.4, trimColor, Enum.Material.Slate)

    -- Glowing central spawn rune disc + outer rune ring flush with the floor.
    local rune = Instance.new("Part")
    rune.Name = "SpawnRune"
    rune.Shape = Enum.PartType.Cylinder
    rune.Anchored = true
    rune.CanCollide = false
    rune.Size = Vector3.new(0.15, 14, 14)
    rune.CFrame = CFrame.new(0, topY + 0.08, 0) * CFrame.Angles(0, 0, math.rad(90))
    rune.Material = Enum.Material.Neon
    rune.Color = accentColor
    rune.Transparency = 0.55
    rune.Parent = folder
    buildKeep(folder, r, topY, wallColor, trimColor, accentColor)
    buildDecor(folder, r, topY, wallColor, trimColor, accentColor)
end

return buildDungeonArena
