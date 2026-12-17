--!strict
-- Enemies (server): authoritative wave spawner, archetypes, ranged bolts, and magnetic loot orbs.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Waves = require(ReplicatedStorage.Framework.Capability.Enemies.Waves)

local Enemies = { Id = "Enemies" }

export type ActiveEnemy = {
    id: number,
    archetype: Waves.Archetype,
    part: BasePart,
    fill: Frame,
    hp: number,
    maxHp: number,
    speed: number,
    reward: number,
    sizeScale: number,
    ranged: boolean,
    fireCooldown: number,
    baseColor: Color3,
    alive: boolean,
}

type ActiveBolt = {
    part: BasePart,
    velocity: Vector3,
    expiresAt: number,
}

type ActiveOrb = {
    part: BasePart,
    reward: number,
    spawnedAt: number,
}

local ARCHETYPE_COLORS: { [Waves.Archetype]: { body: Color3, armor: Color3, eye: Color3 } } = {
    Chaser = {
        body = Color3.fromRGB(196, 44, 72),
        armor = Color3.fromRGB(48, 36, 56),
        eye = Color3.fromRGB(255, 224, 96),
    },
    Ranged = {
        body = Color3.fromRGB(128, 52, 186),
        armor = Color3.fromRGB(38, 24, 58),
        eye = Color3.fromRGB(255, 76, 76),
    },
    Brute = {
        body = Color3.fromRGB(150, 56, 36),
        armor = Color3.fromRGB(64, 48, 42),
        eye = Color3.fromRGB(255, 160, 48),
    },
    Boss = {
        body = Color3.fromRGB(168, 28, 54),
        armor = Color3.fromRGB(40, 28, 48),
        eye = Color3.fromRGB(255, 232, 96),
    },
}

local RANGED_STOP_MIN = 11
local RANGED_STOP_MAX = 22
local RANGED_COOLDOWN = 2.2
local BOLT_SPEED = 28
local BOLT_LIFETIME = 2.5
local BOLT_HIT_RADIUS = 2.4
local ORB_MAGNET_RADIUS = 28
local ORB_PICKUP_RADIUS = 2.6
local ORB_SPEED = 36

local function createEnemyPart(
    folder: Folder,
    id: number,
    position: Vector3,
    spawn: Waves.EnemySpawn
): (BasePart, Frame, Color3)
    local scale = spawn.sizeScale
    local palette = ARCHETYPE_COLORS[spawn.archetype]

    local body = Instance.new("Part")
    body.Name = `Enemy_{id}_{spawn.archetype}`
    body.Size = Vector3.new(3.0 * scale, 3.6 * scale, 3.0 * scale)
    body.Position = position
    body.Anchored = true
    body.CanCollide = false
    body.Material = Enum.Material.SmoothPlastic
    body.Color = palette.body
    body.Parent = folder

    local armor = Instance.new("Part")
    armor.Name = "Armor"
    armor.Size = Vector3.new(3.3 * scale, 1.2 * scale, 3.3 * scale)
    armor.Material = Enum.Material.Slate
    armor.Color = palette.armor
    armor.Anchored = true
    armor.CanCollide = false
    armor.CFrame = body.CFrame * CFrame.new(0, -0.4 * scale, 0)
    armor.Parent = body

    local eyeLeft = Instance.new("Part")
    eyeLeft.Name = "EyeL"
    eyeLeft.Size = Vector3.new(0.45 * scale, 0.45 * scale, 0.3 * scale)
    eyeLeft.Material = Enum.Material.Neon
    eyeLeft.Color = palette.eye
    eyeLeft.Anchored = true
    eyeLeft.CanCollide = false
    eyeLeft.CFrame = body.CFrame * CFrame.new(-0.6 * scale, 0.85 * scale, -1.5 * scale)
    eyeLeft.Parent = body

    local eyeRight = eyeLeft:Clone()
    eyeRight.Name = "EyeR"
    eyeRight.CFrame = body.CFrame * CFrame.new(0.6 * scale, 0.85 * scale, -1.5 * scale)
    eyeRight.Parent = body

    if spawn.archetype == "Boss" then
        local crown = Instance.new("Part")
        crown.Name = "Crown"
        crown.Size = Vector3.new(2.2 * scale, 0.8 * scale, 2.2 * scale)
        crown.Material = Enum.Material.Neon
        crown.Color = Color3.fromRGB(255, 212, 64)
        crown.Anchored = true
        crown.CanCollide = false
        crown.CFrame = body.CFrame * CFrame.new(0, 2.3 * scale, 0)
        crown.Parent = body
    end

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

    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(0, 4)
    bgCorner.Parent = bg

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = if spawn.archetype == "Boss"
        then Color3.fromRGB(255, 196, 64)
        else Color3.fromRGB(255, 84, 84)
    fill.BorderSizePixel = 0
    fill.Parent = bg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = fill

    body:SetAttribute("MaxHp", spawn.hp)
    body:SetAttribute("Archetype", spawn.archetype)
    return body, fill, palette.body
end

local function spawnDamagePopup(folder: Folder, pos: Vector3, amount: number)
    local anchor = Instance.new("Part")
    anchor.Name = "DmgPopup"
    anchor.Size = Vector3.new(0.2, 0.2, 0.2)
    anchor.Position = pos + Vector3.new(0, 2.8, 0)
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.Transparency = 1
    anchor.Parent = folder

    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(70, 26)
    gui.AlwaysOnTop = true
    gui.Parent = anchor

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = Color3.fromRGB(255, 224, 96)
    label.TextStrokeTransparency = 0.2
    label.Text = `-{math.round(amount)}`
    label.Parent = gui

    local tween = TweenService:Create(
        anchor,
        TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Position = anchor.Position + Vector3.new(0, 2.5, 0) }
    )
    tween:Play()
    task.delay(0.48, function()
        anchor:Destroy()
    end)
end

local function spawnDeathBurst(folder: Folder, pos: Vector3, sizeScale: number)
    local ring = Instance.new("Part")
    ring.Name = "DeathBurst"
    ring.Shape = Enum.PartType.Cylinder
    ring.Anchored = true
    ring.CanCollide = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 110, 72)
    ring.Transparency = 0.25
    ring.Size = Vector3.new(0.2, 2 * sizeScale, 2 * sizeScale)
    ring.CFrame = CFrame.new(pos.X, 1.2, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
    ring.Parent = folder

    local tween = TweenService:Create(
        ring,
        TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = Vector3.new(0.2, 9 * sizeScale, 9 * sizeScale), Transparency = 1 }
    )
    tween:Play()
    task.delay(0.3, function()
        ring:Destroy()
    end)
end

local function createLootOrb(folder: Folder, pos: Vector3, reward: number): ActiveOrb
    local orb = Instance.new("Part")
    orb.Name = "LootOrb"
    orb.Shape = Enum.PartType.Ball
    orb.Size = Vector3.new(1.3, 1.3, 1.3)
    orb.Position = Vector3.new(pos.X, 1.8, pos.Z)
    orb.Anchored = true
    orb.CanCollide = false
    orb.Material = Enum.Material.Neon
    orb.Color = Color3.fromRGB(255, 212, 56)
    orb.Parent = folder

    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255, 212, 56)
    light.Range = 8
    light.Brightness = 1.5
    light.Parent = orb

    return {
        part = orb,
        reward = reward,
        spawnedAt = os.clock(),
    }
end

local function createEnemyBolt(folder: Folder, origin: Vector3, target: Vector3): ActiveBolt
    local flat = Vector3.new(target.X - origin.X, 0, target.Z - origin.Z)
    local dir = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, 1)

    local bolt = Instance.new("Part")
    bolt.Name = "EnemyBolt"
    bolt.Shape = Enum.PartType.Ball
    bolt.Size = Vector3.new(1.1, 1.1, 1.1)
    bolt.Position = Vector3.new(origin.X, 2.8, origin.Z) + dir * 1.6
    bolt.Anchored = true
    bolt.CanCollide = false
    bolt.Material = Enum.Material.Neon
    bolt.Color = Color3.fromRGB(255, 58, 58)
    bolt.Parent = folder

    return {
        part = bolt,
        velocity = dir * BOLT_SPEED,
        expiresAt = os.clock() + BOLT_LIFETIME,
    }
end

local function updateEnemyPosition(enemy: ActiveEnemy, nextPos: Vector3, lookAt: Vector3)
    local scale = enemy.sizeScale
    local targetCFrame = CFrame.lookAt(nextPos, Vector3.new(lookAt.X, nextPos.Y, lookAt.Z))
    enemy.part.CFrame = targetCFrame

    local armor = enemy.part:FindFirstChild("Armor")
    local eyeL = enemy.part:FindFirstChild("EyeL")
    local eyeR = enemy.part:FindFirstChild("EyeR")
    local crown = enemy.part:FindFirstChild("Crown")

    if armor and armor:IsA("BasePart") then
        armor.CFrame = targetCFrame * CFrame.new(0, -0.4 * scale, 0)
    end
    if eyeL and eyeL:IsA("BasePart") then
        eyeL.CFrame = targetCFrame * CFrame.new(-0.6 * scale, 0.85 * scale, -1.5 * scale)
    end
    if eyeR and eyeR:IsA("BasePart") then
        eyeR.CFrame = targetCFrame * CFrame.new(0.6 * scale, 0.85 * scale, -1.5 * scale)
    end
    if crown and crown:IsA("BasePart") then
        crown.CFrame = targetCFrame * CFrame.new(0, 2.3 * scale, 0)
    end
end

function Enemies.Init(ctx: any): any
    local settings = Waves.resolve(ctx.Config)
    local killed = Signal.new()
    local lootCollected = Signal.new()
    local waveCleared = Signal.new()

    local folder = Instance.new("Folder")
    folder.Name = "Enemies"
    folder.Parent = Workspace

    local nextId = 0
    local wave = 0
    local nextWaveAt = 0
    local active: { [number]: ActiveEnemy } = {}
    local bolts: { ActiveBolt } = {}
    local orbs: { ActiveOrb } = {}
    local hitCooldowns: { [Player]: number } = {}
    local running = true

    local function countAlive(): number
        local total = 0
        for _, enemy in pairs(active) do
            if enemy.alive then
                total += 1
            end
        end
        return total
    end

    local function resetWaves()
        for _, enemy in pairs(active) do
            enemy.alive = false
            if enemy.part.Parent then
                enemy.part:Destroy()
            end
        end
        table.clear(active)

        for _, bolt in ipairs(bolts) do
            if bolt.part.Parent then
                bolt.part:Destroy()
            end
        end
        table.clear(bolts)

        for _, orb in ipairs(orbs) do
            if orb.part.Parent then
                orb.part:Destroy()
            end
        end
        table.clear(orbs)

        table.clear(hitCooldowns)
        wave = 0
        nextWaveAt = os.clock() + settings.WaveDelaySeconds
    end

    local function spawnWave(waveNumber: number)
        local plan = Waves.planWave(waveNumber, settings)
        wave = plan.wave
        for _, spawn in ipairs(plan.spawns) do
            nextId += 1
            local id = nextId
            local x = math.cos(spawn.angle) * settings.SpawnRadius
            local z = math.sin(spawn.angle) * settings.SpawnRadius
            local y = 1.4 + 1.8 * spawn.sizeScale
            local pos = Vector3.new(x, y, z)
            local part, fill, baseColor = createEnemyPart(folder, id, pos, spawn)
            active[id] = {
                id = id,
                archetype = spawn.archetype,
                part = part,
                fill = fill,
                hp = spawn.hp,
                maxHp = spawn.hp,
                speed = spawn.speed,
                reward = spawn.reward,
                sizeScale = spawn.sizeScale,
                ranged = spawn.ranged,
                fireCooldown = if spawn.ranged then 1.2 else 0,
                baseColor = baseColor,
                alive = true,
            }
        end
    end

    local function damageEnemy(id: number, amount: number, attacker: Player?): boolean
        local enemy = active[id]
        if not enemy or not enemy.alive or amount <= 0 then
            return false
        end
        enemy.hp = math.max(0, enemy.hp - amount)
        enemy.fill.Size = UDim2.fromScale(math.clamp(enemy.hp / enemy.maxHp, 0, 1), 1)
        spawnDamagePopup(folder, enemy.part.Position, amount)
        enemy.part.Color = Color3.fromRGB(255, 255, 255)
        task.delay(0.08, function()
            if enemy.alive and enemy.part.Parent then
                enemy.part.Color = enemy.baseColor
            end
        end)
        if enemy.hp <= 0 then
            enemy.alive = false
            local reward = enemy.reward
            local deathPos = enemy.part.Position
            local scale = enemy.sizeScale
            enemy.part:Destroy()
            active[id] = nil
            spawnDeathBurst(folder, deathPos, scale)
            if reward > 0 then
                table.insert(orbs, createLootOrb(folder, deathPos, reward))
            end
            killed:fire(attacker, reward, wave)
            if countAlive() == 0 then
                nextWaveAt = os.clock() + settings.WaveDelaySeconds
                waveCleared:fire(attacker, wave)
            end
        end
        return true
    end

    local function getActiveEnemies(): { ActiveEnemy }
        local list: { ActiveEnemy } = {}
        for _, enemy in pairs(active) do
            if enemy.alive then
                table.insert(list, enemy)
            end
        end
        return list
    end

    local connection = RunService.Heartbeat:Connect(function(dt: number)
        if not running then
            return
        end
        local players = PlayersService:GetPlayers()
        if #players == 0 then
            return
        end

        local livingPlayers: { { player: Player, root: BasePart, hum: Humanoid } } = {}
        for _, player in ipairs(players) do
            local char = player.Character
            local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
            local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
            if root and root:IsA("BasePart") and hum and hum.Health > 0 then
                table.insert(livingPlayers, { player = player, root = root, hum = hum })
            end
        end

        if #livingPlayers == 0 then
            return
        end

        if countAlive() == 0 and os.clock() >= nextWaveAt then
            spawnWave(wave + 1)
        end

        local now = os.clock()
        for _, enemy in pairs(active) do
            if enemy.alive then
                local nearestEntry: { player: Player, root: BasePart, hum: Humanoid }? = nil
                local bestDist = math.huge
                for _, entry in ipairs(livingPlayers) do
                    local dist = (entry.root.Position - enemy.part.Position).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        nearestEntry = entry
                    end
                end

                if nearestEntry then
                    local current = enemy.part.Position
                    local targetPos = nearestEntry.root.Position
                    local flatDelta = Vector3.new(targetPos.X - current.X, 0, targetPos.Z - current.Z)
                    local dist = flatDelta.Magnitude
                    local yPos = 1.4 + 1.8 * enemy.sizeScale

                    if enemy.ranged then
                        if dist > RANGED_STOP_MAX then
                            local step = math.min(dist, enemy.speed * dt)
                            local nextPos = current + flatDelta.Unit * step
                            updateEnemyPosition(enemy, Vector3.new(nextPos.X, yPos, nextPos.Z), targetPos)
                        elseif dist < RANGED_STOP_MIN and dist > 0.1 then
                            local step = math.min(RANGED_STOP_MIN - dist, enemy.speed * 0.7 * dt)
                            local nextPos = current - flatDelta.Unit * step
                            updateEnemyPosition(enemy, Vector3.new(nextPos.X, yPos, nextPos.Z), targetPos)
                        else
                            updateEnemyPosition(enemy, Vector3.new(current.X, yPos, current.Z), targetPos)
                        end

                        enemy.fireCooldown -= dt
                        if enemy.fireCooldown <= 0 and dist <= RANGED_STOP_MAX + 4 then
                            enemy.fireCooldown = RANGED_COOLDOWN
                            table.insert(bolts, createEnemyBolt(folder, current, targetPos))
                        end
                    else
                        local contactRange = 2.0 + 0.6 * enemy.sizeScale
                        if dist > contactRange then
                            local step = math.min(dist, enemy.speed * dt)
                            local nextPos = current + flatDelta.Unit * step
                            updateEnemyPosition(enemy, Vector3.new(nextPos.X, yPos, nextPos.Z), targetPos)
                        elseif (hitCooldowns[nearestEntry.player] or 0) <= now then
                            hitCooldowns[nearestEntry.player] = now + 1.0
                            nearestEntry.hum:TakeDamage(settings.ContactDamage)
                        end
                    end
                end
            end
        end

        for index = #bolts, 1, -1 do
            local bolt = bolts[index]
            local nextPos = bolt.part.Position + bolt.velocity * dt
            bolt.part.Position = nextPos

            local hit = false
            for _, entry in ipairs(livingPlayers) do
                if (entry.root.Position - nextPos).Magnitude <= BOLT_HIT_RADIUS then
                    entry.hum:TakeDamage(settings.ContactDamage)
                    hit = true
                    break
                end
            end

            if hit or now >= bolt.expiresAt then
                bolt.part:Destroy()
                table.remove(bolts, index)
            end
        end

        for index = #orbs, 1, -1 do
            local orb = orbs[index]
            local orbPos = orb.part.Position
            local nearestEntry: { player: Player, root: BasePart, hum: Humanoid }? = nil
            local bestDist = math.huge
            for _, entry in ipairs(livingPlayers) do
                local dist = (entry.root.Position - orbPos).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    nearestEntry = entry
                end
            end

            if nearestEntry and bestDist <= ORB_PICKUP_RADIUS then
                local reward = orb.reward
                orb.part:Destroy()
                table.remove(orbs, index)
                lootCollected:fire(nearestEntry.player, reward)
            elseif nearestEntry and bestDist <= ORB_MAGNET_RADIUS then
                local delta = nearestEntry.root.Position - orbPos
                local step = math.min(bestDist, ORB_SPEED * dt)
                orb.part.Position = orbPos + delta.Unit * step
            else
                local bob = math.sin((now - orb.spawnedAt) * 4) * 0.25
                orb.part.Position = Vector3.new(orbPos.X, 1.8 + bob, orbPos.Z)
            end
        end
    end)

    return {
        killed = killed,
        lootCollected = lootCollected,
        waveCleared = waveCleared,
        damageEnemy = damageEnemy,
        getActiveEnemies = getActiveEnemies,
        resetWaves = resetWaves,
        currentWave = function(): number
            return wave
        end,
        cleanup = function()
            running = false
            connection:Disconnect()
            folder:Destroy()
        end,
    }
end

function Enemies.Start(ctx: any, api: any)
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")

    api.lootCollected:connect(function(collector: Player?, reward: number)
        if collector and economy and reward > 0 then
            economy.add(collector, reward, "loot_orb")
        end
    end)

    api.killed:connect(function(attacker: Player?, _reward: number)
        if attacker and progress then
            progress.add(attacker, "enemies_killed", 1)
        end
    end)

    api.waveCleared:connect(function(attacker: Player?, _wave: number)
        if progress then
            if attacker then
                progress.add(attacker, "waves_cleared", 1)
            else
                for _, player in ipairs(PlayersService:GetPlayers()) do
                    progress.add(player, "waves_cleared", 1)
                end
            end
        end
    end)
end

function Enemies.Destroy(_ctx: any, api: any)
    api.cleanup()
end

return Enemies
