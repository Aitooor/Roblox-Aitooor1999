--!strict
-- Spawns collectable orbs across the map, floats them, and awards coins on
-- collection. Collection is validated and applied on the server.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local DataService = require(script.Parent.DataService)

local OrbService = {}

type Orb = {
    part: Part,
    prompt: ProximityPrompt,
    basePosition: Vector3,
    phase: number,
    value: number,
    active: boolean,
}

local orbs: { Orb } = {}
local remotes = Remotes.server()
local collectedRemote = remotes.Collected :: RemoteEvent

local function randomSpawn(): Vector3
    local point = Util.randomPointInDisc(Config.MapRadius - 12)
    return Vector3.new(point.X, Config.OrbHeight, point.Z)
end

local function respawn(orb: Orb)
    orb.basePosition = randomSpawn()
    orb.part.Transparency = 0
    orb.prompt.Enabled = true
    orb.active = true
end

local function createOrb()
    local isRare = math.random() < Config.RareChance
    local value = if isRare then Config.RareValue else Config.CommonValue
    local color = if isRare then Color3.fromRGB(255, 120, 220) else Color3.fromRGB(120, 220, 255)
    local basePosition = randomSpawn()

    local part = Instance.new("Part")
    part.Name = if isRare then "RareOrb" else "Orb"
    part.Shape = Enum.PartType.Ball
    part.Size = Vector3.new(3, 3, 3)
    part.Position = basePosition
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = color
    part.Parent = workspace

    local light = Instance.new("PointLight")
    light.Color = color
    light.Range = 14
    light.Brightness = 2
    light.Shadows = false
    light.Parent = part

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = if isRare then "Collect rare orb" else "Collect orb"
    prompt.ObjectText = `+{value}`
    prompt.HoldDuration = 0
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = part

    local orb: Orb = {
        part = part,
        prompt = prompt,
        basePosition = basePosition,
        phase = math.random() * math.pi * 2,
        value = value,
        active = true,
    }

    prompt.Triggered:Connect(function(player: Player)
        if not orb.active then
            return
        end
        orb.active = false
        orb.prompt.Enabled = false
        orb.part.Transparency = 1

        DataService.addOrb(player, orb.value)
        collectedRemote:FireClient(player, orb.value)

        task.delay(Config.OrbRespawnSeconds, function()
            respawn(orb)
        end)
    end)

    table.insert(orbs, orb)
end

function OrbService.Init()
    for _ = 1, Config.OrbCount do
        createOrb()
    end
end

function OrbService.Start()
    RunService.Heartbeat:Connect(function()
        local t = os.clock()
        for _, orb in orbs do
            local bob = math.sin(t * 2 + orb.phase) * 0.6
            local spin = CFrame.Angles(0, t * 1.5 + orb.phase, 0)
            orb.part.CFrame = CFrame.new(orb.basePosition + Vector3.new(0, bob, 0)) * spin
        end
    end)
end

return OrbService
