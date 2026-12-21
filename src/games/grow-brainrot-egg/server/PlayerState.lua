--!strict
-- Authoritative player state, passive CPS loop, offline earnings, and client snapshots.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local PlayerTypes = require(script.Parent.PlayerTypes)

export type Profile = PlayerTypes.Profile

local newProfile = require(script.Parent.NewProfile)
local PlayerState = {}
local profiles: { [Player]: Profile } = {}
local remotesRef: { [string]: RemoteEvent }? = nil

function PlayerState.cpsOf(p: Profile): number
    local total = 0
    for _, c in ipairs(p.creatures) do
        total += MeteorMath.creatureCps(c.baseCps, 1, p.rebirths)
    end
    local mult = if p.ownedPasses.x2_coins then 2 else 1
    if p.ownedPasses.vip then
        mult *= 1.5
    end
    if os.time() < p.coinBoostUntil then
        mult *= 5
    end
    return math.floor(total * mult)
end

function PlayerState.get(player: Player): Profile
    local p = profiles[player]
    if not p then
        p = newProfile()
        profiles[player] = p
    end
    return p
end

function PlayerState.addCoins(player: Player, amount: number)
    if amount > 0 then
        local p, delta = PlayerState.get(player), math.floor(amount)
        p.coins += delta
        p.totalEarned += delta
    end
end

function PlayerState.sync(player: Player)
    if not remotesRef or not player.Parent then
        return
    end
    local p = PlayerState.get(player)
    remotesRef.StateSync:FireClient(player, {
        coins = p.coins,
        cps = PlayerState.cpsOf(p),
        essences = p.essences,
        ownedTools = p.ownedTools,
        equippedTool = p.equippedTool,
        eggs = p.eggs,
        creatureCount = #p.creatures,
        collection = p.collection,
        rebirths = p.rebirths,
        rebirthCost = MeteorMath.rebirthCost(p.rebirths),
        ownedAvatars = p.ownedAvatars,
        equippedAvatar = p.equippedAvatar,
        ownedPasses = p.ownedPasses,
        claimedPlaytime = p.claimedPlaytime,
        freeSpins = p.freeSpins,
        spinCooldown = math.max(0, 900 - (os.time() - p.lastSpin)),
        playSec = math.max(0, os.time() - p.joinTime),
        passPremium = p.passPremium,
    })
end

function PlayerState.start(remotes: { [string]: RemoteEvent })
    remotesRef = remotes
    Players.PlayerAdded:Connect(function(player: Player)
        local p = PlayerState.get(player)
        local offline = math.floor(PlayerState.cpsOf(p) * math.clamp(os.time() - p.lastSeen, 0, 28800) * 0.5)
        PlayerState.addCoins(player, offline)
        p.lastSeen = os.time()
        PlayerState.sync(player)
    end)
    Players.PlayerRemoving:Connect(function(player: Player)
        profiles[player] = nil
    end)
    task.spawn(function()
        while true do
            task.wait(1)
            for _, player in ipairs(Players:GetPlayers()) do
                PlayerState.addCoins(player, PlayerState.cpsOf(PlayerState.get(player)))
                PlayerState.sync(player)
            end
        end
    end)
end

return PlayerState
