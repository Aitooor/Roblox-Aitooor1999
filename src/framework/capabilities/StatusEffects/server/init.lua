--!strict
-- StatusEffects (server): manages timed buffs/debuffs per player, DoT ticks, and snapshots.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local applyDot = require(script.DotApplier)
local Effects = require(ReplicatedStorage.Framework.Capability.StatusEffects.Effects)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local StatusEffects = { Id = "StatusEffects" }
local DEFINITION = { Folder = "StatusEffects", Events = { "State" }, Functions = { "GetState" } }

function StatusEffects.Init(ctx: any): any
    local config = Effects.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, getStateFn = remotes.State :: RemoteEvent, remotes.GetState :: RemoteFunction
    local changed = Signal.new()
    local states: { [Player]: Effects.State } = {}

    local function push(player: Player, now: number)
        local snap = Effects.snapshot(states[player] or Effects.createState(), config, now)
        stateEvent:FireClient(player, snap)
        changed:fire(player, snap)
    end

    getStateFn.OnServerInvoke = function(player: Player): { Effects.SnapshotEntry }
        local now = os.clock()
        local nextState, expired = Effects.tick(states[player] or Effects.createState(), config, now)
        if #expired > 0 then
            states[player] = nextState
        end
        return Effects.snapshot(nextState, config, now)
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        states[player] = nil
    end)

    local ticker = task.spawn(function()
        while true do
            task.wait(0.25)
            local now = os.clock()
            for player, state in pairs(states) do
                local nextState, expired, ticks = Effects.tick(state, config, now)
                if #expired > 0 or #ticks > 0 then
                    states[player] = nextState
                    applyDot(player, ticks)
                    if #expired > 0 then
                        push(player, now)
                    end
                end
            end
        end
    end)

    return {
        changed = changed,
        apply = function(player: Player, effectId: string, duration: number?, stacks: number?)
            local now = os.clock()
            local current = states[player] or Effects.createState()
            local nextState = Effects.apply(current, config, effectId, now, duration, stacks)
            if nextState ~= current then
                states[player] = nextState
                push(player, now)
            end
        end,
        remove = function(player: Player, effectId: string)
            local current = states[player]
            local nextState = if current then Effects.remove(current, effectId) else nil
            if nextState and nextState ~= current then
                states[player] = nextState
                push(player, os.clock())
            end
        end,
        clear = function(player: Player)
            if states[player] then
                states[player] = Effects.createState()
                push(player, os.clock())
            end
        end,
        has = function(player: Player, effectId: string): boolean
            return Effects.has(states[player] or Effects.createState(), effectId, os.clock())
        end,
        getMultiplier = function(player: Player, statKey: string): number
            return Effects.multiplier(states[player] or Effects.createState(), config, statKey, os.clock())
        end,
        removingConn = removingConn,
        ticker = ticker,
    }
end

function StatusEffects.Destroy(_ctx: any, api: any)
    task.cancel(api.ticker)
    api.removingConn:Disconnect()
end

return StatusEffects
