--!strict
-- Authoritative player state, passive CPS loop, offline earnings, and client snapshots.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local PlayerTypes = require(script.Parent.PlayerTypes)

export type Profile = PlayerTypes.Profile

local Storage = require(script.Parent.ProfileStorage)
local newProfile = require(script.Parent.NewProfile)
local flags = require(script.Parent.ProfileFlags)
local PlayerState = {}
local profiles: { [Player]: Profile } = {}
local remotesRef: { [string]: RemoteEvent }? = nil

function PlayerState.luck(p: Profile): number
    local base = if p.ownedPasses.x4_luck then 4 elseif p.ownedPasses.x2_luck then 2 else 1
    return base * (if os.time() < p.luckBoostUntil then 10 else 1)
end

function PlayerState.cpsOf(p: Profile): number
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
    return math.floor(total * mult)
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
    player:SetAttribute("PlazaCoins", p.coins)
    player:SetAttribute("PlazaRebirths", p.rebirths)
    remotesRef.StateSync:FireClient(player, {
        coins = p.coins,
        cps = PlayerState.cpsOf(p),
        essences = p.essences,
        ownedTools = p.ownedTools,
        equippedTool = p.equippedTool,
        eggs = p.eggs,
        creatureCount = #p.creatures,
        autoSell = p.autoSell,
        collection = p.collection,
        rebirths = p.rebirths,
        rebirthCost = MeteorMath.rebirthCost(p.rebirths),
        ownedAvatars = flags(p.ownedAvatars),
        equippedAvatar = p.equippedAvatar,
        ownedPasses = p.ownedPasses,
        claimedPlaytime = flags(p.claimedPlaytime),
        freeSpins = p.freeSpins,
        spinCooldown = math.max(0, 900 - (os.time() - p.lastSpin)),
        playSec = math.max(0, os.time() - p.joinTime),
        daily = require(ReplicatedStorage.Games.GrowBrainrotEgg.Daily).status(p, os.time()),
        passXp = p.passXp,
        seasonClaims = p.seasonClaims,
        passPremium = p.passPremium,
    })
end

function PlayerState.start(remotes: { [string]: RemoteEvent })
    remotesRef = remotes
    require(script.Parent.ProfileLifecycle)(profiles, PlayerState, newProfile, Storage)
end
return PlayerState
