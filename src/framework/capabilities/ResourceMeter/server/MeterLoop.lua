--!strict
-- MeterLoop (server): player lifecycle and Heartbeat stepping for ResourceMeter.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Vitals = require(ReplicatedStorage.Framework.Capability.ResourceMeter.Vitals)

local MeterLoop = {}
local PUSH_INTERVAL = 0.2

local function statesDiffer(a: Vitals.State?, b: Vitals.State, meters: { Vitals.MeterSpec }): boolean
    if not a then
        return true
    end
    for _, meter in ipairs(meters) do
        if math.abs((a[meter.Id] or 0) - (b[meter.Id] or 0)) >= 0.05 then
            return true
        end
    end
    return false
end

function MeterLoop.start(api: any)
    local meters: { Vitals.MeterSpec } = api.meters
    local states: { [Player]: Vitals.State } = api.states

    local function initPlayer(player: Player)
        states[player] = states[player] or Vitals.newState(meters)
        api.pushState(player)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        initPlayer(player)
    end
    table.insert(api.connections, Players.PlayerAdded:Connect(initPlayer))
    table.insert(
        api.connections,
        Players.PlayerRemoving:Connect(function(player: Player)
            states[player] = nil
            api.lastPushed[player] = nil
        end)
    )

    local pushAccumulator = 0
    table.insert(
        api.connections,
        RunService.Heartbeat:Connect(function(dt: number)
            if not api.running then
                return
            end
            for player, state in pairs(states) do
                states[player] = Vitals.step(state, meters, dt)
            end
            pushAccumulator += dt
            if pushAccumulator >= PUSH_INTERVAL then
                pushAccumulator = 0
                for player, state in pairs(states) do
                    if statesDiffer(api.lastPushed[player], state, meters) then
                        api.pushState(player)
                    end
                end
            end
        end)
    )
end

return MeterLoop
