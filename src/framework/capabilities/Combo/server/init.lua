--!strict
-- Combo (server): tracks per-player hit streaks, Fever mode, and multipliers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Streak = require(ReplicatedStorage.Framework.Capability.Combo.Streak)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Combo = { Id = "Combo" }
local DEFINITION = { Folder = "Combo", Events = { "State", "Fever" }, Functions = { "GetState" } }

function Combo.Init(ctx: any): any
    local config = Streak.normalise(ctx.Config)
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent, feverEvent = remotes.State :: RemoteEvent, remotes.Fever :: RemoteEvent
    local getStateFn = remotes.GetState :: RemoteFunction
    local changed = Signal.new()
    local states: { [Player]: Streak.State } = {}

    local function snapshotFor(state: Streak.State): { [string]: any }
        return {
            Count = state.Count,
            Multiplier = Streak.multiplier(state, config),
            TierLabel = Streak.tier(state, config).Label,
            Fever = Streak.isFever(state, config),
            ExpiresAt = state.ExpiresAt,
            WindowSeconds = config.WindowSeconds,
        }
    end

    local function applyState(player: Player, nextState: Streak.State, prevFever: boolean): { [string]: any }
        states[player] = nextState
        local snap = snapshotFor(nextState)
        stateEvent:FireClient(player, snap)
        if snap.Fever ~= prevFever then
            feverEvent:FireClient(player, snap)
        end
        changed:fire(player, snap)
        return snap
    end

    local function syncPlayer(player: Player, now: number): Streak.State
        local current = states[player] or Streak.createState()
        local ticked = Streak.tick(current, config, now)
        if ticked.Count ~= current.Count then
            applyState(player, ticked, Streak.isFever(current, config))
        end
        return ticked
    end

    getStateFn.OnServerInvoke = function(player: Player): { [string]: any }
        return snapshotFor(syncPlayer(player, os.clock()))
    end

    local removingConn = Players.PlayerRemoving:Connect(function(player: Player)
        states[player] = nil
    end)

    local ticker = task.spawn(function()
        while true do
            task.wait(0.25)
            local now = os.clock()
            for player, _ in pairs(states) do
                syncPlayer(player, now)
            end
        end
    end)

    return {
        changed = changed,
        record = function(player: Player, amount: number?): { [string]: any }
            local now = os.clock()
            local prev = syncPlayer(player, now)
            local nextState = Streak.hit(prev, config, now, amount)
            return applyState(player, nextState, Streak.isFever(prev, config))
        end,
        getMultiplier = function(player: Player): number
            return Streak.multiplier(syncPlayer(player, os.clock()), config)
        end,
        reset = function(player: Player)
            local prev = states[player] or Streak.createState()
            if prev.Count > 0 then
                applyState(player, Streak.createState(), Streak.isFever(prev, config))
            end
        end,
        removingConn = removingConn,
        ticker = ticker,
    }
end

function Combo.Destroy(_ctx: any, api: any)
    task.cancel(api.ticker)
    api.removingConn:Disconnect()
end

return Combo
