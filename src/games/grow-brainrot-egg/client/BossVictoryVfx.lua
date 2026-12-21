--!strict
-- Celebratory gold and neon confetti fountain when the plaza boss is defeated.

local Debris = game:GetService("Debris")

local BossVictoryVfx = {}

local BURST_ORIGIN = Vector3.new(0, 8, 0)
local CLEANUP_DELAY = 3

local function makeEmitter(
    parent: Instance,
    color: ColorSequence,
    speed: NumberRange,
    size: number,
    life: NumberRange,
    count: number
)
    local emitter = Instance.new("ParticleEmitter")
    emitter.Rate = 0
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = color
    emitter.LightEmission = 1
    emitter.SpreadAngle = Vector2.new(65, 65)
    emitter.EmissionDirection = Enum.NormalId.Top
    emitter.Speed = speed
    emitter.Size = NumberSequence.new(size, 0)
    emitter.Lifetime = life
    emitter.Acceleration = Vector3.new(0, -28, 0)
    emitter.Drag = 1.5
    emitter.RotSpeed = NumberRange.new(-180, 180)
    emitter.Rotation = NumberRange.new(0, 360)
    emitter.Parent = parent
    emitter:Emit(count)
end

local function spawnFountain()
    local host = Instance.new("Part")
    host.Name = "BossVictoryFountain"
    host.Size = Vector3.new(1, 1, 1)
    host.Position = BURST_ORIGIN
    host.Transparency = 1
    host.Anchored = true
    host.CanCollide = false
    host.CanQuery = false
    host.CanTouch = false
    host.CastShadow = false
    host.Parent = workspace

    local goldColor = ColorSequence.new(Color3.fromRGB(255, 245, 160), Color3.fromRGB(255, 170, 20))
    local neonColor = ColorSequence.new(Color3.fromRGB(80, 255, 230), Color3.fromRGB(255, 90, 220))
    makeEmitter(host, goldColor, NumberRange.new(22, 42), 1.2, NumberRange.new(1.1, 2.0), 65)
    makeEmitter(host, neonColor, NumberRange.new(18, 36), 0.95, NumberRange.new(1.2, 2.3), 55)
    Debris:AddItem(host, CLEANUP_DELAY)
end

function BossVictoryVfx.start(remotes: { [string]: RemoteEvent })
    local wasActive = false
    remotes.BossSync.OnClientEvent:Connect(function(boss: any)
        local isActive = typeof(boss) == "table" and boss.active == true
        if wasActive and not isActive then
            spawnFountain()
        end
        wasActive = isActive
    end)
end

return BossVictoryVfx
