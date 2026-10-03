--!strict
-- Collectables (server): spawns the pickups and awards them. Every pickup goes through
-- the pure claim rule, so a faked prompt cannot become free coins.
--
-- Mode "World" (the default) puts the pickups on the world Worldgen generates and takes
-- them away with the chunk that held them, which is what makes an endless world
-- playable. Mode "Disc" fills a fixed ring instead.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Claim = require(ReplicatedStorage.Framework.Capability.Collectables.Claim)
local Plan = require(ReplicatedStorage.Framework.Capability.Collectables.Plan)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Util = require(ReplicatedStorage.Framework.Core.Util)

local Collectables = { Id = "Collectables" }

local DEFAULT_SEED = 20260927
local DEFAULT_ANIMATION_SECONDS = 0.1
local DEFAULT_ANIMATION_RADIUS = 200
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

local function number(value: any, fallback: number, label: string, minimum: number): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value or value < minimum then
        error(`{label} must be a number of at least {minimum}`, 2)
    end
    return value
end

function Collectables.Init(ctx: any): any
    local settings = settingsFrom(ctx.Config)
    local seed = number(settings.Seed, DEFAULT_SEED, "Collectables.Seed", 0)
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local collected = Signal.new()
    local respawnSeconds = tonumber(settings.RespawnSeconds) or 6

    local items: { Record } = {}
    local byChunk: { [string]: { Record } } = {}
    -- Set false by Destroy: the world's signals must not re-populate what was torn down.
    local running = true
    local connections: { any } = {}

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
            -- The caller decides the phase, so a chunk rebuilt later bobs the same way.
            phase = where.Phase or (#items * 1.7),
            value = where.Value,
            active = true,
        }

        -- One claim, two doors: the prompt for whoever looks for it, and touch for everyone else.
        -- The genre promises "run into the orbs", and a prompt nobody was told about is a mechanic
        -- nobody uses. The same pure rule and the same `active` flag guard both, so a touch and a
        -- press can never pay twice.
        local function claim(player: Player)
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
                if record.part.Parent == nil then
                    return
                end
                record.active = true
                prompt.Enabled = true
                part.Transparency = 0
            end)
        end

        prompt.Triggered:Connect(claim)
        part.Touched:Connect(function(hit: BasePart)
            local player = Players:GetPlayerFromCharacter(hit.Parent)
            if player then
                claim(player)
            end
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
    local worldgen: any = nil
    local spawnFor: any = nil

    local function spawnDisc()
        for index, item in ipairs(Plan.generate(settings, seed, HELPERS)) do
            makeOrb({
                X = item.X,
                Y = item.Y,
                Z = item.Z,
                Value = item.Value,
                Rare = item.Rare,
                Phase = index * 1.7,
                Name = if item.Rare then `RareOrb{index}` else `Orb{index}`,
            })
        end
    end

    -- World mode wires later, in this capability's `Start` (see `wireWorld` below): whether
    -- `Worldgen` has initialised is the kernel's business, and a hard error here turned a question
    -- of boot order into a boot failure. Disc mode needs nothing from a world at all.
    local wireWorld: (() -> ())? = nil

    if mode == "World" then
        -- Looked up best-effort for now; the world is wired in `wireWorld` below, which runs from
        -- `Start` once every Init is done.
        worldgen = ctx.get("Worldgen")

        spawnFor = function(cx: number, cz: number, platforms: { any })
            local key = worldgen.key(cx, cz)
            if byChunk[key] then
                return
            end
            local records: { Record } = {}
            for index, platform in ipairs(platforms) do
                local placements = Plan.forPlatform(settings, seed, index, platform, HELPERS)
                for position, placement in ipairs(placements) do
                    records[#records + 1] = makeOrb({
                        X = platform.X + placement.OffsetX,
                        Y = platform.Y + placement.OffsetY,
                        Z = platform.Z + placement.OffsetZ,
                        Value = placement.Value,
                        Rare = placement.Rare,
                        Phase = (index + position) * 1.7,
                        Name = `Orb{cx}_{cz}_{index}_{position}`,
                    })
                end
            end
            byChunk[key] = records
        end

        -- The three world bindings below belong together, and they belong in `wireWorld`: the signals
        -- and the catch-up only make sense against a world that has had its own `Init`. `wireWorld`
        -- runs from this capability's `Start`, once every `Init` is done — whatever order the two
        -- initialised in. Finding no `Worldgen` there can only mean the game misdeclares one, and
        -- *that* is worth failing loudly over.
        wireWorld = function()
            worldgen = ctx.get("Worldgen")
            if not worldgen then
                error(`Collectables.Mode = "World" needs the Worldgen capability`, 2)
            end

            worldgen.built:connect(function(cx: number, cz: number, platforms: { any })
                if not running then
                    return
                end
                spawnFor(cx, cz, platforms)
            end)

            -- The world may have been built before the wiring ran, so ask what is already
            -- there instead of relying on order.
            for _, chunk in ipairs(worldgen.live()) do
                spawnFor(chunk.cx, chunk.cz, chunk.platforms)
            end

            -- The pickups leave with the chunk that held them, so an endless game does not
            -- accumulate Instances.
            table.insert(
                connections,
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
            )
        end
    else
        spawnDisc()
    end

    return {
        wireWorld = wireWorld,
        collected = collected,
        items = items,
        byChunk = byChunk,
        connections = connections,
        isRunning = function(): boolean
            return running
        end,
        animationSeconds = number(settings.AnimationSeconds, DEFAULT_ANIMATION_SECONDS, "AnimationSeconds", 0.03),
        animationRadius = number(settings.AnimationRadius, DEFAULT_ANIMATION_RADIUS, "AnimationRadius", 1),
        count = function(): number
            return #items
        end,
        stop = function()
            running = false
        end,
        -- A round-based game needs the arena to start over: the pickups go, and the same
        -- ones come back (the layout is a function of the seed, so a round is repeatable).
        reset = function()
            -- A teardown must not be undone by a round ending.
            if not running then
                return
            end
            for _, record in ipairs(items) do
                record.part:Destroy()
            end
            table.clear(items)
            table.clear(byChunk)
            if mode == "World" then
                for _, chunk in ipairs(worldgen.live()) do
                    spawnFor(chunk.cx, chunk.cz, chunk.platforms)
                end
            else
                spawnDisc()
            end
        end,
    }
end

function Collectables.Start(_ctx: any, api: any)
    -- World mode wires before the first sweep: this `Start` runs after every `Init`, so by the
    -- time it asks, the world has had its turn. A game in Disc mode has no `wireWorld` at all.
    if api.wireWorld then
        api.wireWorld()
    end
    task.spawn(function()
        while api.isRunning() do
            task.wait(api.animationSeconds)

            -- Only the orbs a player can see are animated, at a bounded rate: a world of
            -- a thousand orbs must not cost a thousand writes a frame.
            local roots: { Vector3 } = {}
            for _, player in ipairs(Players:GetPlayers()) do
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root and root:IsA("BasePart") then
                    table.insert(roots, root.Position)
                end
            end
            if #roots == 0 then
                continue
            end

            local reach = api.animationRadius
            local now = os.clock()
            for _, record in ipairs(api.items) do
                for _, position in ipairs(roots) do
                    if (position - record.base).Magnitude <= reach then
                        local bob = math.sin(now * 2 + record.phase) * 0.6
                        record.part.CFrame = CFrame.new(record.base + Vector3.new(0, bob, 0))
                        break
                    end
                end
            end
        end
    end)
end

function Collectables.Destroy(_ctx: any, api: any)
    api.stop()
    -- Disconnect first: a world signal arriving after the teardown would re-populate the
    -- pickups this is about to remove.
    for _, connection in ipairs(api.connections) do
        connection:Disconnect()
    end
    table.clear(api.connections)
    for _, record in ipairs(api.items) do
        record.part:Destroy()
    end
    table.clear(api.items)
    table.clear(api.byChunk)
end

return Collectables
