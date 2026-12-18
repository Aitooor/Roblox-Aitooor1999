--!strict
-- Bounties (server): escalates killers' bounties and pays victims' bounties out.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Board = require(ReplicatedStorage.Framework.Capability.Bounties.Board)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Bounties = { Id = "Bounties" }
local DEFINITION = { Folder = "Bounties", Events = { "State", "Claimed" }, Functions = { "GetTop" } }

function Bounties.Init(ctx: any): any
    local economy = ctx.get("Economy")
    local config = Board.normalise(ctx.Config)
    local state = Board.createState()
    local claimedSignal = Signal.new()

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local claimedEvent = remotes.Claimed :: RemoteEvent
    local getTop = remotes.GetTop :: RemoteFunction

    local function key(player: Player): string
        return tostring(player.UserId)
    end

    local function push()
        stateEvent:FireAllClients(Board.snapshot(state, config))
    end

    local function recordKill(killer: Player, victim: Player): Board.KillResult
        local result = Board.recordKill(state, config, key(killer), killer.Name, key(victim))
        if result.ClaimedCoins > 0 then
            economy.add(killer, result.ClaimedCoins, "bounty_claim")
            claimedEvent:FireClient(killer, victim.Name, result.ClaimedCoins)
            claimedSignal:fire(killer, victim, result.ClaimedCoins)
        end
        push()
        return result
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        state.bounties[key(player)] = nil
        push()
    end)
    Players.PlayerAdded:Connect(function(player: Player)
        stateEvent:FireClient(player, Board.snapshot(state, config))
    end)

    getTop.OnServerInvoke = function(): Board.Snapshot
        return Board.snapshot(state, config)
    end

    return {
        recordKill = recordKill,
        getBounty = function(player: Player): number
            return Board.bountyOf(state, key(player))
        end,
        topWanted = function(): { Board.Row }
            return Board.topWanted(state)
        end,
        claimed = claimedSignal,
    }
end

return Bounties
