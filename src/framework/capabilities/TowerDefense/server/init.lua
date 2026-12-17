--!strict
-- TowerDefense (server): builds the neon path and tower pads in Workspace/TowerDefenseArena,
-- runs enemy waves along waypoints, fires placed towers at the nearest enemy in range, and
-- awards coins + progress kills.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Path = require(ReplicatedStorage.Framework.Capability.TowerDefense.Path)

local TowerDefense = { Id = "TowerDefense" }
local DEFINITION = { Folder = "TowerDefense", Events = { "State" }, Functions = { "Place" } }

local WAVE_INTERVAL = 6
local ENEMY_SPAWN_INTERVAL = 1.1
local BASE_ENEMY_HP = 40
local BASE_ENEMY_SPEED = 10
local BASE_ENEMY_REWARD = 10

type ActiveTower = {
    padIndex: number,
    tower: Path.TowerDef,
    owner: Player?,
    part: Part,
    cooldown: number,
}

type ActiveEnemy = {
    part: Part,
    wpIndex: number,
    hp: number,
    maxHp: number,
    speed: number,
    reward: number,
    alive: boolean,
}

local function toVector3(p: Path.Point): Vector3
    return Vector3.new(p.x, p.y, p.z)
end

local function fromVector3(v: Vector3): Path.Point
    return { x = v.X, y = v.Y, z = v.Z }
end

local function createPathSegments(parent: Instance)
    local waypoints = Path.Waypoints
    for i = 1, #waypoints - 1 do
        local a = toVector3(waypoints[i])
        local b = toVector3(waypoints[i + 1])
        local delta = b - a
        local length = delta.Magnitude
        if length > 0 then
            local seg = Instance.new("Part")
            seg.Name = `PathSegment_{i}`
            seg.Anchored = true
            seg.CanCollide = false
            seg.Material = Enum.Material.Neon
            seg.Color = Color3.fromRGB(56, 200, 255)
            seg.Size = Vector3.new(4, 0.4, length + 4)
            seg.CFrame = CFrame.lookAt((a + b) * 0.5, b)
            seg.Parent = parent
        end
    end
end

local function createTowerPads(parent: Instance): { Part }
    local pads: { Part } = {}
    for index, pt in ipairs(Path.TowerPads) do
        local pad = Instance.new("Part")
        pad.Name = `TowerPad_{index}`
        pad.Anchored = true
        pad.CanCollide = true
        pad.Material = Enum.Material.Neon
        pad.Color = Color3.fromRGB(90, 255, 140)
        pad.Size = Vector3.new(5, 0.8, 5)
        pad.Position = toVector3(pt)
        pad.Parent = parent
        pads[index] = pad
    end
    return pads
end

local function towerColor(id: string): Color3
    if id == "Sniper" then
        return Color3.fromRGB(255, 196, 64)
    elseif id == "Frost" then
        return Color3.fromRGB(110, 225, 255)
    end
    return Color3.fromRGB(255, 96, 96)
end

function TowerDefense.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local progress = ctx.get("Progress")
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local placeFunction = remotes.Place :: RemoteFunction

    local existing = Workspace:FindFirstChild("TowerDefenseArena")
    if existing then
        existing:Destroy()
    end

    local arena = Instance.new("Folder")
    arena.Name = "TowerDefenseArena"
    arena.Parent = Workspace

    createPathSegments(arena)
    local padParts = createTowerPads(arena)

    local occupied: { [number]: ActiveTower } = {}
    local enemies: { ActiveEnemy } = {}
    local wave = 0
    local nextWaveAt = 1
    local spawningWave = false
    local running = true
    local connections: { RBXScriptConnection } = {}

    local function buildCatalogPayload(): { any }
        local list: { any } = {}
        for _, id in ipairs(Path.TowerOrder) do
            local def = Path.getTower(id)
            if def then
                table.insert(list, {
                    Id = def.Id,
                    Name = def.Name,
                    Cost = def.Cost,
                    Range = def.Range,
                    Damage = def.Damage,
                    Rate = def.Rate,
                })
            end
        end
        return list
    end

    local function occupiedCount(): number
        local count = 0
        for _ in pairs(occupied) do
            count += 1
        end
        return count
    end

    local function pushPlayer(player: Player)
        stateEvent:FireClient(player, {
            Coins = economy.get(player),
            Wave = wave,
            OccupiedCount = occupiedCount(),
            TotalPads = #Path.TowerPads,
            Towers = buildCatalogPayload(),
        })
    end

    local function pushAll()
        for _, player in ipairs(Players:GetPlayers()) do
            pushPlayer(player)
        end
    end

    local function firstOpenPad(): number?
        for i = 1, #Path.TowerPads do
            if occupied[i] == nil then
                return i
            end
        end
        return nil
    end

    local function placeTower(player: Player, towerId: string, padIndex: number?): (boolean, string?)
        local targetPad = if padIndex ~= nil then padIndex else firstOpenPad()
        if targetPad == nil then
            return false, "no open pads"
        end
        local def = Path.getTower(towerId)
        local coins = economy.get(player)
        local ok, reason = Path.canPlace(targetPad, occupied, coins, def)
        if not ok or def == nil then
            return false, reason
        end

        economy.add(player, -def.Cost, "tower_place")

        local padPos = toVector3(Path.TowerPads[targetPad])
        local part = Instance.new("Part")
        part.Name = `Tower_{def.Id}_{targetPad}`
        part.Anchored = true
        part.CanCollide = false
        part.Material = Enum.Material.SmoothPlastic
        part.Color = towerColor(def.Id)
        part.Size = Vector3.new(3, 5, 3)
        part.Position = padPos + Vector3.new(0, 2.9, 0)
        part.Parent = arena

        local padPart = padParts[targetPad]
        if padPart then
            padPart.Color = Color3.fromRGB(120, 130, 150)
        end

        occupied[targetPad] = {
            padIndex = targetPad,
            tower = def,
            owner = player,
            part = part,
            cooldown = 0,
        }
        pushAll()
        return true, nil
    end

    placeFunction.OnServerInvoke = function(player: Player, towerId: string, padIndex: number?): (boolean, string?)
        if type(towerId) ~= "string" then
            return false, "invalid tower"
        end
        return placeTower(player, towerId, padIndex)
    end

    local function spawnEnemy(waveNum: number)
        local start = toVector3(Path.Waypoints[1])
        local part = Instance.new("Part")
        part.Name = `Enemy_W{waveNum}`
        part.Anchored = true
        part.CanCollide = false
        part.Material = Enum.Material.SmoothPlastic
        part.Color = Color3.fromRGB(220, 60, 80)
        part.Size = Vector3.new(2.4, 2.4, 2.4)
        part.Position = start
        part.Parent = arena

        local maxHp = BASE_ENEMY_HP + (waveNum - 1) * 15
        table.insert(enemies, {
            part = part,
            wpIndex = 2,
            hp = maxHp,
            maxHp = maxHp,
            speed = BASE_ENEMY_SPEED + math.min(waveNum, 10) * 0.5,
            reward = BASE_ENEMY_REWARD + math.floor(waveNum / 2) * 2,
            alive = true,
        })
    end

    local function spawnWave(waveNum: number)
        spawningWave = true
        local count = 3 + waveNum * 2
        task.spawn(function()
            for _ = 1, count do
                if not running then
                    break
                end
                spawnEnemy(waveNum)
                task.wait(ENEMY_SPAWN_INTERVAL)
            end
            spawningWave = false
            nextWaveAt = WAVE_INTERVAL
        end)
    end

    local function awardKill(owner: Player?, reward: number)
        if owner and owner.Parent == Players then
            economy.add(owner, reward, "td_kill")
            progress.add(owner, "td_kills", 1)
            return
        end
        for _, player in ipairs(Players:GetPlayers()) do
            economy.add(player, reward, "td_kill")
            progress.add(player, "td_kills", 1)
        end
    end

    table.insert(
        connections,
        RunService.Heartbeat:Connect(function(dt: number)
            if not running then
                return
            end

            if not spawningWave and #enemies == 0 then
                nextWaveAt -= dt
                if nextWaveAt <= 0 then
                    wave += 1
                    pushAll()
                    spawnWave(wave)
                end
            end

            for i = #enemies, 1, -1 do
                local enemy = enemies[i]
                if not enemy.alive or enemy.part.Parent == nil then
                    table.remove(enemies, i)
                else
                    local targetWp = Path.Waypoints[enemy.wpIndex]
                    if not targetWp then
                        enemy.alive = false
                        enemy.part:Destroy()
                        table.remove(enemies, i)
                    else
                        local targetPos = toVector3(targetWp)
                        local currentPos = enemy.part.Position
                        local delta = targetPos - currentPos
                        local dist = delta.Magnitude
                        local step = enemy.speed * dt
                        if dist <= step then
                            enemy.part.Position = targetPos
                            enemy.wpIndex += 1
                        elseif dist > 0 then
                            enemy.part.Position = currentPos + delta.Unit * step
                        end
                    end
                end
            end

            for _, towerEntry in pairs(occupied) do
                towerEntry.cooldown = math.max(0, towerEntry.cooldown - dt)
                if towerEntry.cooldown <= 0 and #enemies > 0 then
                    local towerPos = fromVector3(towerEntry.part.Position)
                    local nearest: ActiveEnemy? = nil
                    local bestDist = towerEntry.tower.Range
                    for _, enemy in ipairs(enemies) do
                        if enemy.alive then
                            local d = Path.distance(towerPos, fromVector3(enemy.part.Position))
                            if d <= bestDist then
                                bestDist = d
                                nearest = enemy
                            end
                        end
                    end
                    if nearest then
                        towerEntry.cooldown = 1 / math.max(0.1, towerEntry.tower.Rate)
                        nearest.hp -= towerEntry.tower.Damage
                        if nearest.hp <= 0 then
                            nearest.alive = false
                            nearest.part:Destroy()
                            awardKill(towerEntry.owner, nearest.reward)
                        end
                    end
                end
            end
        end)
    )

    table.insert(
        connections,
        Players.PlayerAdded:Connect(function(player: Player)
            pushPlayer(player)
        end)
    )

    table.insert(
        connections,
        economy.changed:connect(function(player: Player)
            pushPlayer(player)
        end)
    )

    pushAll()

    return {
        arena = arena,
        connections = connections,
        stop = function()
            running = false
        end,
        place = placeTower,
    }
end

function TowerDefense.Destroy(_ctx: any, api: any)
    if api.stop then
        api.stop()
    end
    if api.connections then
        for _, conn in ipairs(api.connections) do
            conn:Disconnect()
        end
        table.clear(api.connections)
    end
    if api.arena then
        api.arena:Destroy()
        api.arena = nil
    end
end

return TowerDefense
