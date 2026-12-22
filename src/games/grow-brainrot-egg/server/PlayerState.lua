--!strict
-- Authoritative player state, passive CPS loop, offline earnings, and client snapshots.

local Players = game:GetService("Players")
local PlayerTypes = require(script.Parent.PlayerTypes)

export type Profile = PlayerTypes.Profile

local FriendBoostService = require(script.Parent.FriendBoostService)
local Storage = require(script.Parent.ProfileStorage)
local newProfile = require(script.Parent.NewProfile)
local PlotMilestones = require(script.Parent.PlotMilestones)
local snapshot = require(script.Parent.ProfileSnapshot)
local PlayerRates = require(script.Parent.PlayerRates)
local PlayerState = {}
local profiles: { [Player]: Profile } = {}
local remotesRef: { [string]: RemoteEvent }? = nil

PlayerState.luck = PlayerRates.luck
PlayerState.cpsOf = PlayerRates.cpsOf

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

function PlayerState.addCoins(player: Player, amount: number, txType: string?, itemSku: string?)
    if amount > 0 then
        local p, delta = PlayerState.get(player), math.floor(amount)
        p.coins += delta
        p.totalEarned += delta
        local hub = require(script.Parent.AnalyticsHub)
        if txType then
            hub.coinSource(player, delta, p.coins, txType, itemSku)
        else
            hub.queueCoins(player, delta, p.coins)
        end
    end
end

function PlayerState.locale(player: Player): string
    local p = profiles[player]
    if p and type(p.language) == "string" and #p.language > 0 then
        return p.language
    end
    return player.LocaleId or "en"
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
    player:SetAttribute("PreferredLocale", p.language or "")
    local friends = FriendBoostService.count(player)
    remotesRef.StateSync:FireClient(player, snapshot(p, PlayerState.cpsOf(p, friends), PlayerState.luck(p, friends)))
end

function PlayerState.start(remotes: { [string]: RemoteEvent })
    remotesRef = remotes
    if remotes.SetLanguage then
        local pack = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.LocalePack)
        remotes.SetLanguage.OnServerEvent:Connect(function(player: Player, code: any)
            local p = PlayerState.peek(player)
            if not p or type(code) ~= "string" then
                return
            end
            local norm = string.lower(code)
            if norm == "auto" then
                p.language = nil
            elseif pack.isSupported(norm) then
                p.language = norm:sub(1, 2)
            else
                return
            end
            PlayerState.sync(player)
        end)
    end
    require(script.Parent.ProfileLifecycle)(profiles, PlayerState, newProfile, Storage)
end

return PlayerState
