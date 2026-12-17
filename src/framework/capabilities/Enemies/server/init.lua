--!strict
-- Enemies (server): authoritative wave spawner and chasing enemy simulation.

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
    part: BasePart,
    fill: Frame,
    hp: number,
    maxHp: number,
    speed: number,
    reward: number,
    alive: boolean,
}

local function createEnemyPart(folder: Folder, id: number, position: Vector3, hp: number): (BasePart, Frame)
    local body = Instance.new("Part")
    body.Name = `Enemy_{id}`
    body.Size = Vector3.new(3.0, 3.6, 3.0)
    body.Position = position
    body.Anchored = true
    body.CanCollide = false
    body.Material = Enum.Material.SmoothPlastic
    body.Color = Color3.fromRGB(196, 44, 72)
    body.Parent = folder

    local armor = Instance.new("Part")
    armor.Name = "Armor"
    armor.Size = Vector3.new(3.3, 1.2, 3.3)
    armor.Material = Enum.Material.Slate
    armor.Color = Color3.fromRGB(48, 36, 56)
    armor.Anchored = true
    armor.CanCollide = false
    armor.CFrame = body.CFrame * CFrame.new(0, -0.4, 0)
    armor.Parent = body

    local eyeLeft = Instance.new("Part")
    eyeLeft.Name = "EyeL"
    eyeLeft.Size = Vector3.new(0.45, 0.45, 0.3)
    eyeLeft.Material = Enum.Material.Neon
    eyeLeft.Color = Color3.fromRGB(255, 224, 96)
    eyeLeft.Anchored = true
    eyeLeft.CanCollide = false
    eyeLeft.CFrame = body.CFrame * CFrame.new(-0.6, 0.85, -1.5)
    eyeLeft.Parent = body

    local eyeRight = eyeLeft:Clone()
    eyeRight.Name = "EyeR"
    eyeRight.CFrame = body.CFrame * CFrame.new(0.6, 0.85, -1.5)
    eyeRight.Parent = body

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "HpBar"
    billboard.Size = UDim2.fromOffset(62, 10)
    billboard.StudsOffset = Vector3.new(0, 3.2, 0)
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
    fill.BackgroundColor3 = Color3.fromRGB(255, 84, 84)
    fill.BorderSizePixel = 0
    fill.Parent = bg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = fill

    body:SetAttribute("MaxHp", hp)
    return body, fill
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

local function spawnDeathBurst(folder: Folder, pos: Vector3)
    local ring = Instance.new("Part")
    ring.Name = "DeathBurst"
    ring.Shape = Enum.PartType.Cylinder
    ring.Anchored = true
    ring.CanCollide = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 110, 72)
    ring.Transparency = 0.25
    ring.Size = Vector3.new(0.2, 2, 2)
    ring.CFrame = CFrame.new(pos.X, 1.2, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
    ring.Parent = folder

    local tween = TweenService:Create(
        ring,
        TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = Vector3.new(0.2, 9, 9), Transparency = 1 }
    )
    tween:Play()
    task.delay(0.3, function()
        ring:Destroy()
    end)
end

local function updateEnemyPosition(enemy: ActiveEnemy, nextPos: Vector3, lookAt: Vector3)
    local targetCFrame = CFrame.lookAt(nextPos, Vector3.new(lookAt.X, nextPos.Y, lookAt.Z))
    enemy.part.CFrame = targetCFrame
    local armor = enemy.part:FindFirstChild("Armor")
    local eyeL = enemy.part:FindFirstChild("EyeL")
    local eyeR = enemy.part:FindFirstChild("EyeR")
    if armor and armor:IsA("BasePart") then
        armor.CFrame = targetCFrame * CFrame.new(0, -0.4, 0)
    end
    if eyeL and eyeL:IsA("BasePart") then
        eyeL.CFrame = targetCFrame * CFrame.new(-0.6, 0.85, -1.5)
    end
    if eyeR and eyeR:IsA("BasePart") then
        eyeR.CFrame = targetCFrame * CFrame.new(0.6, 0.85, -1.5)
    end
end

function Enemies.Init(ctx: any): any
    local settings = Waves.resolve(ctx.Config)
    local killed = Signal.new()
    local waveCleared = Signal.new()

    local folder = Instance.new("Folder")
    folder.Name = "Enemies"
    folder.Parent = Workspace

    local nextId = 0
    local wave = 0
    local nextWaveAt = 0
    local active: { [number]: ActiveEnemy } = {}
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

    local function spawnWave(waveNumber: number)
        local plan = Waves.planWave(waveNumber, settings)
        wave = plan.wave
        for _, angle in ipairs(plan.spawnAngles) do
            nextId += 1
            local id = nextId
            local x = math.cos(angle) * settings.SpawnRadius
            local z = math.sin(angle) * settings.SpawnRadius
            local pos = Vector3.new(x, 3.2, z)
            local part, fill = createEnemyPart(folder, id, pos, plan.hp)
            active[id] = {
                id = id,
                part = part,
                fill = fill,
                hp = plan.hp,
                maxHp = plan.hp,
                speed = plan.speed,
                reward = plan.reward,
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
                enemy.part.Color = Color3.fromRGB(196, 44, 72)
            end
        end)
        if enemy.hp <= 0 then
            enemy.alive = false
            local reward = enemy.reward
            local deathPos = enemy.part.Position
            enemy.part:Destroy()
            active[id] = nil
            spawnDeathBurst(folder, deathPos)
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

        if countAlive() == 0 and os.clock() >= nextWaveAt then
            spawnWave(wave + 1)
        end

        local now = os.clock()
        for _, enemy in pairs(active) do
            if enemy.alive then
                local nearestPlayer: Player? = nil
                local nearestPos: Vector3? = nil
                local bestDist = math.huge
                for _, player in ipairs(players) do
                    local char = player.Character
                    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
                    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
                    if root and root:IsA("BasePart") and hum and hum.Health > 0 then
                        local dist = (root.Position - enemy.part.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            nearestPlayer = player
                            nearestPos = root.Position
                        end
                    end
                end

                if nearestPos and nearestPlayer then
                    local current = enemy.part.Position
                    local flatDelta = Vector3.new(nearestPos.X - current.X, 0, nearestPos.Z - current.Z)
                    local dist = flatDelta.Magnitude
                    if dist > 2.2 then
                        local step = math.min(dist, enemy.speed * dt)
                        local nextPos = current + flatDelta.Unit * step
                        updateEnemyPosition(enemy, Vector3.new(nextPos.X, 3.2, nextPos.Z), nearestPos)
                    elseif (hitCooldowns[nearestPlayer] or 0) <= now then
                        hitCooldowns[nearestPlayer] = now + 1.0
                        local char = nearestPlayer.Character
                        local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
                        if hum then
                            hum:TakeDamage(settings.ContactDamage)
                        end
                    end
                end
            end
        end
    end)

    return {
        killed = killed,
        waveCleared = waveCleared,
        damageEnemy = damageEnemy,
        getActiveEnemies = getActiveEnemies,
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

    api.killed:connect(function(attacker: Player?, reward: number)
        if attacker and economy and reward > 0 then
            economy.grant(attacker, reward)
        end
        if attacker and progress then
            progress.increment(attacker, "enemies_killed", 1)
        end
    end)

    api.waveCleared:connect(function(attacker: Player?, _wave: number)
        if progress then
            if attacker then
                progress.increment(attacker, "waves_cleared", 1)
            else
                for _, player in ipairs(PlayersService:GetPlayers()) do
                    progress.increment(player, "waves_cleared", 1)
                end
            end
        end
    end)
end

function Enemies.Destroy(_ctx: any, api: any)
    api.cleanup()
end

return Enemies
