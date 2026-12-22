--!strict
-- Authoritative player state, passive CPS loop, offline earnings, and client snapshots.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CollectionRewards = require(ReplicatedStorage.Games.GrowBrainrotEgg.CollectionRewards)
local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local FriendBoost = require(ReplicatedStorage.Games.GrowBrainrotEgg.FriendBoost)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local PlayerTypes = require(script.Parent.PlayerTypes)

export type Profile = PlayerTypes.Profile

local FriendBoostService = require(script.Parent.FriendBoostService)
local Storage = require(script.Parent.ProfileStorage)
local newProfile = require(script.Parent.NewProfile)
local PlotMilestones = require(script.Parent.PlotMilestones)
local snapshot = require(script.Parent.ProfileSnapshot)
local PlayerState = {}
local profiles: { [Player]: Profile } = {}
local remotesRef: { [string]: RemoteEvent }? = nil

function PlayerState.luck(p: Profile, friendCount: number?): number
    local base = if p.ownedPasses.x4_luck then 4 elseif p.ownedPasses.x2_luck then 2 else 1
    local boost = if os.time() < p.luckBoostUntil then 10 else 1
    local mult = CollectionRewards.luckMultiplier(p.claimedMilestones) * EnchantRules.luckMult(p.toolEnchant)
    return base * boost * mult * FriendBoost.luckMultiplier(friendCount or 0)
end

function PlayerState.cpsOf(p: Profile, friendCount: number?): number
    local total = 0
    for _, c in ipairs(p.creatures) do
        total += MeteorMath.creatureCps(c.baseCps, 1, p.rebirths)
    end
    local mult = if p.ownedPasses.x2_coins then 2 else 1
    if p.ownedPasses.vip then
        mult *= 1.5
    end
    if os.time() < p.megaUntil then
        mult *= 10
    elseif os.time() < p.coinBoostUntil then
        mult *= 5
    end
    return math.floor(
        total * mult * EnchantRules.coinMult(p.toolEnchant) * FriendBoost.coinMultiplier(friendCount or 0)
    )
end

function PlayerState.peek(player: Player): Profile?
    return profiles[player]
end

function PlayerState.get(player: Player): Profile
    local deadline = os.clock() + 25
    while not profiles[player] and player.Parent == Players and os.clock() < deadline do
        task.wait()
    end
    assert(profiles[player], "Profile unavailable")
    return profiles[player]
end

function PlayerState.save(player: Player): boolean
    return profiles[player] ~= nil and Storage.save(player, profiles[player])
end

local function totalPlayed(p: PlayerTypes.Profile): number
    return math.floor((p.playedSeconds or 0) + math.max(0, os.time() - (p.joinTime or os.time())))
end

function PlayerState.pulse(player: Player, cps: number)
    local p = profiles[player]
    if p and remotesRef and player.Parent then
        player:SetAttribute("PlazaCoins", p.coins)
        player:SetAttribute("PlazaPlaytime", totalPlayed(p))
        remotesRef.StatePulse:FireClient(player, { coins = p.coins, cps = cps, rebirths = p.rebirths })
    end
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
    PlotMilestones.update(player, p.collection)
    if #p.creatures > 0 and not p.milestoneTimes.FirstPet then
        require(script.Parent.JourneyMetrics)(player, p, "FirstPet")
    end
    player:SetAttribute("StarterEgg", p.starterEgg)
    player:SetAttribute("PlazaCoins", p.coins)
    player:SetAttribute("PlazaRebirths", p.rebirths)
    player:SetAttribute("PlazaPlaytime", totalPlayed(p))
    local friends = FriendBoostService.count(player)
    remotesRef.StateSync:FireClient(player, snapshot(p, PlayerState.cpsOf(p, friends), PlayerState.luck(p, friends)))
end

function PlayerState.start(remotes: { [string]: RemoteEvent })
    remotesRef = remotes
    require(script.Parent.ProfileLifecycle)(profiles, PlayerState, newProfile, Storage)
end

return PlayerState
