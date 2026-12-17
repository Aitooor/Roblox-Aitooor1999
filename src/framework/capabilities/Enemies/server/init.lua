--!strict
-- Enemies (server): authoritative wave spawner, archetypes, ranged bolts, and magnetic loot orbs.

local PlayersService = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Waves = require(ReplicatedStorage.Framework.Capability.Enemies.Waves)
local Bolts = require(script.Bolts)
local Damage = require(script.Damage)
local EnemyAI = require(script.EnemyAI)
local Integration = require(script.Integration)
local Orbs = require(script.Orbs)
local PlayerQuery = require(script.Players)
local Types = require(script.Types)
local WaveControl = require(script.Waves)

local Enemies = { Id = "Enemies" }

export type ActiveEnemy = Types.ActiveEnemy

function Enemies.Init(ctx: any): any
    local folder = Instance.new("Folder")
    folder.Name = "Enemies"
    folder.Parent = Workspace

    local state: Types.State = {
        settings = Waves.resolve(ctx.Config),
        folder = folder,
        nextId = 0,
        wave = 0,
        nextWaveAt = 0,
        active = {},
        bolts = {},
        orbs = {},
        hitCooldowns = {},
        killed = Signal.new(),
        lootCollected = Signal.new(),
        waveCleared = Signal.new(),
    }
    local running = true

    local connection = RunService.Heartbeat:Connect(function(dt: number)
        if not running or #PlayersService:GetPlayers() == 0 then
            return
        end
        local living = PlayerQuery.living()
        if #living == 0 then
            return
        end
        if WaveControl.countAlive(state) == 0 and os.clock() >= state.nextWaveAt then
            WaveControl.spawn(state, state.wave + 1)
        end
        local now = os.clock()
        EnemyAI.step(state, living, dt, now)
        Bolts.step(state, living, dt, now)
        Orbs.step(state, living, dt, now)
    end)

    return {
        killed = state.killed,
        lootCollected = state.lootCollected,
        waveCleared = state.waveCleared,
        damageEnemy = function(id: number, amount: number, attacker: Player?): boolean
            return Damage.apply(state, id, amount, attacker)
        end,
        getActiveEnemies = function(): { Types.ActiveEnemy }
            return WaveControl.list(state)
        end,
        resetWaves = function()
            WaveControl.reset(state)
        end,
        currentWave = function(): number
            return state.wave
        end,
        cleanup = function()
            running = false
            connection:Disconnect()
            folder:Destroy()
        end,
    }
end

function Enemies.Start(ctx: any, api: any)
    Integration.wire(ctx, api)
end

function Enemies.Destroy(_ctx: any, api: any)
    api.cleanup()
end

return Enemies
