--!strict
-- Server-authoritative cosmetic R15 Avatar service using MorphR15 + aura particles.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Avatars = require(ReplicatedStorage.Games.GrowBrainrotEgg.Avatars)
local PlayerState = require(script.Parent.PlayerState)

local AvatarService = {}

local attachAura = require(script.Parent.AvatarAura)

function AvatarService.start(remotes: { [string]: RemoteEvent }, morphApi: any)
    local function available(id: number): boolean
        return morphApi ~= nil and morphApi.hasSkin(id)
    end
    local function applyAvatar(player: Player, id: number)
        local spec = Avatars.byId(id) or Avatars.byId(1)
        if not spec then
            return
        end
        if morphApi and type(morphApi.hasSkin) == "function" and morphApi.hasSkin(spec.id) then
            morphApi.apply(player, spec.id)
        end
        if player.Character then
            attachAura(player.Character, spec.aura)
        end
    end

    local function bindPlayer(player: Player)
        player.CharacterAdded:Connect(function()
            task.defer(function()
                applyAvatar(player, PlayerState.get(player).equippedAvatar)
            end)
        end)
        if player.Character then
            applyAvatar(player, PlayerState.get(player).equippedAvatar)
        end
    end

    Players.PlayerAdded:Connect(bindPlayer)
    for _, plr in ipairs(Players:GetPlayers()) do
        bindPlayer(plr)
    end

    remotes.EquipAvatar.OnServerEvent:Connect(function(player: Player, avatarId: any)
        local id = if type(avatarId) == "number" then math.floor(avatarId) else 0
        local p = PlayerState.get(player)
        if not p.ownedAvatars[id] or not available(id) then
            return
        end
        p.equippedAvatar = id
        applyAvatar(player, id)
        PlayerState.sync(player)
    end)

    remotes.BuyAvatar.OnServerEvent:Connect(function(player: Player, avatarId: any)
        local id = if type(avatarId) == "number" then math.floor(avatarId) else 0
        local spec = Avatars.byId(id)
        if not spec or not available(id) then
            return
        end
        local p = PlayerState.get(player)
        if p.ownedAvatars[id] then
            p.equippedAvatar = id
            applyAvatar(player, id)
            PlayerState.sync(player)
            return
        end
        if spec.source ~= "coins" or p.coins < spec.cost then
            if spec.source == "coins" then
                require(script.Parent.FallbackOffers).send(
                    player,
                    remotes,
                    "avatar_" .. tostring(id),
                    spec.name,
                    spec.cost
                )
                return
            end
            remotes.RobuxPrompt:FireClient(player, {
                itemId = "avatar_" .. tostring(id),
                label = spec.name,
                coinCost = spec.cost,
                robuxPrice = spec.robux,
            })
            return
        end
        p.coins -= spec.cost
        require(script.Parent.AnalyticsHub).coinSink(player, spec.cost, p.coins, nil, "avatar_" .. tostring(id))
        p.ownedAvatars[id] = true
        p.equippedAvatar = id
        applyAvatar(player, id)
        PlayerState.sync(player)
    end)
end

return AvatarService
