--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Combat = require(script.Parent.Combat)
local Enemies = require(script.Parent.Enemies)
local Push = require(script.Parent.Push)
local Types = require(script.Parent.Types)

local Loop = {}

local function tick(state: Types.State, dt: number)
    if not state.running then
        return
    end
    if not state.spawningWave and #state.enemies == 0 then
        state.nextWaveAt -= dt
        if state.nextWaveAt <= 0 then
            state.wave += 1
            Push.all(state)
            Enemies.spawnWave(state, state.wave)
        end
    end
    Enemies.advance(state, dt)
    Combat.fire(state, dt)
end

function Loop.connect(state: Types.State)
    local connections = state.connections
    table.insert(
        connections,
        RunService.Heartbeat:Connect(function(dt: number)
            tick(state, dt)
        end)
    )
    table.insert(
        connections,
        Players.PlayerAdded:Connect(function(player: Player)
            Push.player(state, player)
        end)
    )
    table.insert(
        connections,
        state.economy.changed:connect(function(player: Player)
            Push.player(state, player)
        end)
    )
end

return Loop
