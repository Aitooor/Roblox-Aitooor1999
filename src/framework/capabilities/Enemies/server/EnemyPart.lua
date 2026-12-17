--!strict
-- Builds the enemy body, armor, eyes, crown and HP bar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Waves = require(ReplicatedStorage.Framework.Capability.Enemies.Waves)
local Palette = require(script.Parent.Palette)

local EnemyPart = {}

local function part(name: string, size: Vector3, material: Enum.Material, color: Color3): Part
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Material = material
    p.Color = color
    p.Anchored = true
    p.CanCollide = false
    return p
end

local function corner(parent: Instance)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = parent
end

local function hpBar(body: Part, scale: number, boss: boolean): Frame
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "HpBar"
    billboard.Size = UDim2.fromOffset(math.round(62 * scale), 10)
    billboard.StudsOffset = Vector3.new(0, 3.2 * scale, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = body

    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(20, 14, 24)
    bg.BorderSizePixel = 0
    bg.Parent = billboard
    corner(bg)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = if boss then Color3.fromRGB(255, 196, 64) else Color3.fromRGB(255, 84, 84)
    fill.BorderSizePixel = 0
    fill.Parent = bg
    corner(fill)
    return fill
end

function EnemyPart.create(
    folder: Folder,
    id: number,
    position: Vector3,
    spawn: Waves.EnemySpawn
): (BasePart, Frame, Color3)
    local scale = spawn.sizeScale
    local palette = Palette[spawn.archetype]

    local body = part(
        `Enemy_{id}_{spawn.archetype}`,
        Vector3.new(3.0 * scale, 3.6 * scale, 3.0 * scale),
        Enum.Material.SmoothPlastic,
        palette.body
    )
    body.Position = position
    body.Parent = folder

    local armorSize = Vector3.new(3.3 * scale, 1.2 * scale, 3.3 * scale)
    local armor = part("Armor", armorSize, Enum.Material.Slate, palette.armor)
    armor.CFrame = body.CFrame * CFrame.new(0, -0.4 * scale, 0)
    armor.Parent = body

    local eyeSize = Vector3.new(0.45 * scale, 0.45 * scale, 0.3 * scale)
    local eyeLeft = part("EyeL", eyeSize, Enum.Material.Neon, palette.eye)
    eyeLeft.CFrame = body.CFrame * CFrame.new(-0.6 * scale, 0.85 * scale, -1.5 * scale)
    eyeLeft.Parent = body

    local eyeRight = eyeLeft:Clone()
    eyeRight.Name = "EyeR"
    eyeRight.CFrame = body.CFrame * CFrame.new(0.6 * scale, 0.85 * scale, -1.5 * scale)
    eyeRight.Parent = body

    local boss = spawn.archetype == "Boss"
    if boss then
        local crownSize = Vector3.new(2.2 * scale, 0.8 * scale, 2.2 * scale)
        local crown = part("Crown", crownSize, Enum.Material.Neon, Color3.fromRGB(255, 212, 64))
        crown.CFrame = body.CFrame * CFrame.new(0, 2.3 * scale, 0)
        crown.Parent = body
    end

    local fill = hpBar(body, scale, boss)
    body:SetAttribute("MaxHp", spawn.hp)
    body:SetAttribute("Archetype", spawn.archetype)
    return body, fill, palette.body
end

return EnemyPart
