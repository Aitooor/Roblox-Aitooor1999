--!strict
-- Collectables (server): spawns the pickups and awards them. Every pickup goes
-- through the pure claim rule, so a faked prompt cannot become free coins, and the
-- capability touches no other capability's internals.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Claim = require(ReplicatedStorage.Framework.Capabilities.Collectables.Claim)
local Plan = require(ReplicatedStorage.Framework.Capabilities.Collectables.Plan)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local Collectables = { Id = "Collectables" }

local SEED = 20260927
local REACH = 16
local COMMON = Color3.fromRGB(120, 220, 255)
local RARE = Color3.fromRGB(255, 120, 220)

local HELPERS: Plan.Helpers = { hash = Util.hash, rng = Util.rng }

type Record = {
    part: BasePart,
    prompt: ProximityPrompt,
    base: Vector3,
    phase: number,
    value: number,
    active: boolean,
}

local function settingsFrom(config: any): any
    if type(config) == "table" and type(config.Collectables) == "table" then
        return config.Collectables
    end
    return {}
end

function Collectables.Init(ctx: any): any
    local settings = settingsFrom(ctx.Config)
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local collected = Signal.new()
    local respawnSeconds = tonumber(settings.RespawnSeconds) or 6

    local items: { Record } = {}

    for index, item in ipairs(Plan.generate(settings, SEED, HELPERS)) do
        local part = Instance.new("Part")
        part.Name = if item.Rare then `RareOrb{index}` else `Orb{index}`
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(3, 3, 3)
        part.Position = Vector3.new(item.X, item.Y, item.Z)
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Color = if item.Rare then RARE else COMMON
        part.Parent = Workspace

        local light = Instance.new("PointLight")
        light.Color = part.Color
        light.Range = 14
        light.Brightness = 2
        light.Shadows = false
        light.Parent = part

        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText = if item.Rare then "Collect rare orb" else "Collect orb"
        prompt.ObjectText = `+{item.Value}`
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 12
        prompt.RequiresLineOfSight = false
        prompt.Parent = part

        local record: Record = {
            part = part,
            prompt = prompt,
            base = part.Position,
            phase = index * 1.7,
            value = item.Value,
            active = true,
        }

        prompt.Triggered:Connect(function(player: Player)
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root or not root:IsA("BasePart") then
                return
            end

            -- The pure rule decides: live collectable, and the player close enough.
            local claimable = Claim.canTake(
                { active = record.active, X = record.base.X, Y = record.base.Y, Z = record.base.Z },
                { X = root.Position.X, Y = root.Position.Y, Z = root.Position.Z },
                REACH
            )
            if not claimable then
                return
            end

            record.active = false
            prompt.Enabled = false
            part.Transparency = 1

            economy.add(player, record.value, "collectable")
            progress.add(player, "orbs", 1)
            collected:fire(player, record.value)

            task.delay(respawnSeconds, function()
                record.active = true
                prompt.Enabled = true
                part.Transparency = 0
            end)
        end)

        table.insert(items, record)
    end

    return {
        collected = collected,
        items = items,
        count = function(): number
            return #items
        end,
    }
end

function Collectables.Start(_ctx: any, api: any)
    RunService.Heartbeat:Connect(function()
        local now = os.clock()
        for _, record in ipairs(api.items) do
            local bob = math.sin(now * 2 + record.phase) * 0.6
            record.part.CFrame = CFrame.new(record.base + Vector3.new(0, bob, 0))
        end
    end)
end

return Collectables
