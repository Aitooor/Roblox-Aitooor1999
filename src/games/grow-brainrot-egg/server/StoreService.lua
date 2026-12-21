--!strict
-- Handles Robux store purchases, GamePasses, Server Meteor Shower, and Studio dev-test fulfillment.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Avatars = require(ReplicatedStorage.Games.GrowBrainrotEgg.Avatars)
local MonetizationIds = require(ReplicatedStorage.Games.GrowBrainrotEgg.MonetizationIds)
local PlayerState = require(script.Parent.PlayerState)

local StoreService = {}

function StoreService.start(
    remotes: { [string]: RemoteEvent },
    spawnBossFn: () -> (),
    announceFn: ((string, string, string) -> ())?
)
    local function fulfill(player: Player, key: string)
        local p = PlayerState.get(player)
        local avatarId = tonumber(string.match(key, "^avatar_(%d+)$") or "")
        if avatarId and Avatars.byId(avatarId) then
            p.ownedAvatars[avatarId] = true
            p.equippedAvatar = avatarId
            remotes.ToastMsg:FireClient(player, "Avatar unlocked!")
            PlayerState.sync(player)
            return
        end
        local prod = MonetizationIds.byKey(key)
        if not prod then
            return
        end
        if prod.kind == "pass" then
            p.ownedPasses[key] = true
        elseif key == "server_meteor_shower" then
            PlayerState.addCoins(player, 2500)
            p.eggs.neon_egg = (p.eggs.neon_egg or 0) + 1
            if announceFn then
                announceFn("legendary", "METEOR SHOWER!", player.DisplayName .. " summoned Mythic Meteors!")
            end
        elseif key == "server_glitch_boss" then
            spawnBossFn()
            if announceFn then
                announceFn("secret", "GLITCH BOSS!", player.DisplayName .. " summoned the Glitch Boss!")
            end
        elseif key == "boost_x5_15m" then
            p.coinBoostUntil = os.time() + 900
        elseif key == "boost_x10_30m" then
            p.coinBoostUntil = os.time() + 1800
            p.luckBoostUntil = os.time() + 1800
        elseif key == "skip_rebirth" then
            p.rebirths += 1
            p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
        elseif key == "secret_egg_pack" then
            p.eggs.secret_glitch_egg = (p.eggs.secret_glitch_egg or 0) + 3
        elseif key == "spins_x5" then
            p.freeSpins += 5
        elseif key == "season_pass_premium" then
            p.passPremium = true
            p.ownedAvatars[7] = true
        else
            PlayerState.addCoins(player, 1000)
        end
        remotes.ToastMsg:FireClient(player, "Unlocked: " .. prod.label)
        PlayerState.sync(player)
    end

    remotes.BuyRobuxItem.OnServerEvent:Connect(function(player: Player, itemKey: any)
        if type(itemKey) ~= "string" then
            return
        end
        local prod = MonetizationIds.byKey(itemKey)
        if prod and prod.id > 0 then
            if prod.kind == "pass" then
                MarketplaceService:PromptGamePassPurchase(player, prod.id)
            else
                MarketplaceService:PromptProductPurchase(player, prod.id)
            end
            return
        end
        if RunService:IsStudio() then
            fulfill(player, itemKey)
        else
            remotes.ToastMsg:FireClient(player, "Product ID not set yet")
        end
    end)
end

return StoreService
