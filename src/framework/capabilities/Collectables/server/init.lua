--!strict
-- Collectables (server): spawns the pickups and awards them. Every pickup goes through
-- the pure claim rule, so a faked prompt cannot become free coins.
--
-- Mode "World" (the default) puts the pickups on the world Worldgen generates and
-- takes them away with the chunk that held them, which is what makes an endless world
-- playable. Mode "Disc" fills a fixed ring instead.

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
    local byChunk: { [string]: { Record } } = {}

    local function makeOrb(where: any): Record
        local part = Instance.new("Part")
        part.Name = where.Name
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(3, 3, 3)
        part.Position = Vector3.new(where.X, where.Y, where.Z)
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Color = if where.Rare then RARE else COMMON
        part.Parent = Workspace

        local light = Instance.new("PointLight")
        light.Color = part.Color
        light.Range = 14
        light.Brightness = 2
        light.Shadows = false
        light.Parent = part

        local prompt = Instance.new("ProximityPrompt")
        prompt.ActionText = if where.Rare then "Collect rare orb" else "Collect orb"
        prompt.ObjectText = `+{where.Value}`
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 12
        prompt.RequiresLineOfSight = false
        prompt.Parent = part

        local record: Record = {
            part = part,
            prompt = prompt,
            base = part.Position,
            phase = #items * 1.7,
            value = where.Value,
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
        return record
    end

    local function forget(record: Record)
        local at = table.find(items, record)
        if at then
            table.remove(items, at)
        end
        record.part:Destroy()
    end

    local mode = if type(settings.Mode) == "string" then settings.Mode else "World"
    if mode == "World" then
        -- Looked up lazily rather than declared: "Disc" mode needs no world, so a game
        -- without Worldgen must still boot. In "World" mode it is required, and that is
        -- said clearly instead of failing later on a nil.
        local worldgen = ctx.get("Worldgen")
        if not worldgen then
            error(`Collectables.Mode = "World" needs the Worldgen capability`, 2)
        end

        local function spawnFor(cx: number, cz: number, platforms: { any })
            local key = worldgen.key(cx, cz)
            if byChunk[key] then
                return
            end
            local records: { Record } = {}
            for index, platform in ipairs(platforms) do
                local placements = Plan.forPlatform(settings, SEED, index, platform, HELPERS)
                for position, placement in ipairs(placements) do
                    records[#records + 1] = makeOrb({
                        X = platform.X + placement.OffsetX,
                        Y = platform.Y + placement.OffsetY,
                        Z = platform.Z + placement.OffsetZ,
                        Value = placement.Value,
                        Rare = placement.Rare,
                        Name = `Orb{cx}_{cz}_{index}_{position}`,
                    })
                end
            end
            byChunk[key] = records
        end

        worldgen.built:connect(function(cx: number, cz: number, platforms: { any })
            spawnFor(cx, cz, platforms)
        end)

        -- The world may have been built before this capability initialised (the spawn
        -- chunk always is), so ask what is already there instead of relying on order.
        for _, chunk in ipairs(worldgen.live()) do
            spawnFor(chunk.cx, chunk.cz, chunk.platforms)
        end

        -- The pickups leave with the chunk that held them, so an endless game does not
        -- accumulate Instances.
        worldgen.removed:connect(function(cx: number, cz: number)
            local key = worldgen.key(cx, cz)
            local records = byChunk[key]
            if not records then
                return
            end
            for _, record in ipairs(records) do
                forget(record)
            end
            byChunk[key] = nil
        end)
    else
        for index, item in ipairs(Plan.generate(settings, SEED, HELPERS)) do
            makeOrb({
                X = item.X,
                Y = item.Y,
                Z = item.Z,
                Value = item.Value,
                Rare = item.Rare,
                Name = if item.Rare then `RareOrb{index}` else `Orb{index}`,
            })
        end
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
