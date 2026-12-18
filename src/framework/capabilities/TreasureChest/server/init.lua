--!strict
-- TreasureChest (server): validates cost and cooldowns, rolls rarity with pity,
-- updates Economy, and fires State/Opened remotes and the opened signal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loot = require(ReplicatedStorage.Framework.Capability.TreasureChest.Loot)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

type PlayerState = { pity: { [string]: number }, cooldowns: { [string]: number } }

local TreasureChest = { Id = "TreasureChest" }
local DEFINITION = { Folder = "TreasureChest", Events = { "State", "Opened" }, Functions = { "Open" } }

function TreasureChest.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local chests = Loot.normalise(ctx.Config)
    local openedSignal = Signal.new()
    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local openedEvent = remotes.Opened :: RemoteEvent
    local openFunction = remotes.Open :: RemoteFunction
    local stateByPlayer: { [Player]: PlayerState } = {}

    local function ensureState(player: Player): PlayerState
        local entry = stateByPlayer[player]
        if not entry then
            entry = { pity = {}, cooldowns = {} }
            stateByPlayer[player] = entry
        end
        return entry
    end

    local function push(player: Player)
        local entry = stateByPlayer[player]
        local cooldowns = if entry then entry.cooldowns else {} :: { [string]: number }
        local pity = if entry then entry.pity else {} :: { [string]: number }
        stateEvent:FireClient(player, {
            Chests = Loot.snapshot(chests, economy.get(player), cooldowns, os.time()),
            Pity = pity,
        })
    end

    local function open(player: Player, chestId: string): (boolean, any)
        local chest = Loot.findChest(chests, chestId)
        if not chest then
            return false, "unknown_chest"
        end
        local now, entry = os.time(), ensureState(player)
        local ok, reason, remaining = Loot.canOpen(chest, economy.get(player), now, entry.cooldowns[chest.Id])
        if not ok then
            push(player)
            return false, if reason == "cooldown" then `wait {remaining}s` else reason
        end
        economy.add(player, -chest.Cost, "chest_open")
        entry.cooldowns[chest.Id] = now
        local payload: any = Loot.roll(chest, entry.pity[chest.Id] or 0)
        entry.pity[chest.Id] = payload.NewPity
        economy.add(player, payload.RewardCoins, "chest_reward")
        payload.ChestId = chest.Id
        payload.ChestLabel = chest.Label
        openedEvent:FireClient(player, payload)
        openedSignal:fire(player, chest.Id, payload)
        push(player)
        return true, payload
    end

    local conns = {
        Players.PlayerAdded:Connect(push),
        Players.PlayerRemoving:Connect(function(player: Player)
            stateByPlayer[player] = nil
        end),
        economy.changed:connect(function(player: Player)
            if player.Parent == Players then
                push(player)
            end
        end),
    }
    for _, player in ipairs(Players:GetPlayers()) do
        push(player)
    end
    openFunction.OnServerInvoke = open
    return { open = open, opened = openedSignal, push = push, conns = conns, stateByPlayer = stateByPlayer }
end

function TreasureChest.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.conns or {}) do
        conn:Disconnect()
    end
    table.clear(api.stateByPlayer)
end

return TreasureChest
