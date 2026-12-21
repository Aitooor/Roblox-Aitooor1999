--!strict
-- Ambient glowing shooting stars streaking high across the night sky.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local SkyMeteors = {}

local STAR_COLORS = {
    Color3.fromRGB(255, 240, 170),
    Color3.fromRGB(160, 230, 255),
    Color3.fromRGB(255, 200, 255),
    Color3.fromRGB(255, 255, 255),
}

local rng = Random.new()
local started = false

local function spawnStar()
    local angle = rng:NextNumber(0, math.pi * 2)
    local radius = rng:NextNumber(190, 280)
    local height = rng:NextNumber(140, 210)
    local startPos = Vector3.new(math.cos(angle) * radius, height, math.sin(angle) * radius)
    local tangent = Vector3.new(-math.sin(angle), 0, math.cos(angle))
    local dir = if rng:NextInteger(0, 1) == 0 then 1 else -1
    local endPos = startPos + tangent * (dir * rng:NextNumber(160, 250)) - Vector3.new(0, rng:NextNumber(55, 95), 0)
    local duration = rng:NextNumber(1.1, 1.8)
    local color = STAR_COLORS[rng:NextInteger(1, #STAR_COLORS)]

    local star = Instance.new("Part")
    star.Name = "SkyMeteor"
    star.Shape = Enum.PartType.Ball
    star.Size = Vector3.new(1.2, 1.2, 1.2)
    star.Material = Enum.Material.Neon
    star.Color = color
    star.Anchored = true
    star.CanCollide = false
    star.CanQuery = false
    star.CanTouch = false
    star.CastShadow = false
    star.CFrame = CFrame.lookAt(startPos, endPos)

    local att0 = Instance.new("Attachment")
    att0.Position = Vector3.new(0, 0.5, 0)
    att0.Parent = star
    local att1 = Instance.new("Attachment")
    att1.Position = Vector3.new(0, -0.5, 0)
    att1.Parent = star

    local trail = Instance.new("Trail")
    trail.Attachment0 = att0
    trail.Attachment1 = att1
    trail.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
    trail.LightEmission = 1
    trail.Lifetime = 0.55
    trail.FaceCamera = true
    trail.Transparency = NumberSequence.new(0, 1)
    trail.WidthScale = NumberSequence.new(1.2, 0)
    trail.Parent = star
    star.Parent = workspace

    local tween = TweenService:Create(star, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Position = endPos })
    tween:Play()
    Debris:AddItem(star, duration + 0.65)
end

function SkyMeteors.start()
    if started then
        return
    end
    started = true
    task.spawn(function()
        while true do
            task.wait(rng:NextNumber(3, 6))
            spawnStar()
        end
    end)
end

return SkyMeteors
