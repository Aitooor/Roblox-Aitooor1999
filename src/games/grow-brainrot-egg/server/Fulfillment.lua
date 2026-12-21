--!strict
-- Handles Robux store purchases, GamePasses, Server Meteor Shower, and Studio dev-test fulfillment.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Avatars = require(ReplicatedStorage.Games.GrowBrainrotEgg.Avatars)
local MonetizationIds = require(ReplicatedStorage.Games.GrowBrainrotEgg.MonetizationIds)
local PlayerState = require(script.Parent.PlayerState)

return function(remotes: any, spawnBossFn: any, announceFn: any, triggerShowerFn: ((Player?) -> ())?)
    return function(player: Player, key: string)
        local p = PlayerState.get(player)
        local avatarId = tonumber(string.match(key, "^avatar_(%d+)$") or "")
        if avatarId and Avatars.byId(avatarId) then
            local skins = ReplicatedStorage:FindFirstChild("SkinsR15")
            if not skins or not skins:FindFirstChild(tostring(avatarId)) then
                return
            end
            p.ownedAvatars[avatarId] = true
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
            require(script.Parent.PassPerks)(player, p, player.Character)
        elseif key == "server_meteor_shower" then
            PlayerState.addCoins(player, 2500)
            p.eggs.neon_egg = (p.eggs.neon_egg or 0) + 1
            if triggerShowerFn then
                triggerShowerFn(player)
            elseif announceFn then
                announceFn("legendary", "METEOR SHOWER!", player.DisplayName .. " summoned Mythic Meteors!")
            end
        elseif key == "server_glitch_boss" then
            spawnBossFn()
            if announceFn then
                announceFn("secret", "GLITCH BOSS!", player.DisplayName .. " summoned the Glitch Boss!")
            end
        elseif key == "boost_x5_15m" then
            p.coinBoostUntil = math.max(p.coinBoostUntil, os.time()) + 900
        elseif key == "boost_x10_30m" then
            p.megaUntil = math.max(p.megaUntil, os.time()) + 1800
            p.luckBoostUntil = math.max(p.luckBoostUntil, os.time()) + 1800
        elseif key == "skip_rebirth" then
            p.challengeDone = false
            p.journeyProgress, p.journeyAlt = 0, 0
            p.rebirths += 1
            p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 1
        elseif key == "secret_egg_pack" then
            p.eggs.secret_glitch_egg = (p.eggs.secret_glitch_egg or 0) + 3
        elseif key == "spins_x5" then
            p.freeSpins += 5
        elseif key == "instant_hatch" then
            p.eggs.meteor_egg = (p.eggs.meteor_egg or 0) + 1
            p.luckBoostUntil = math.max(p.luckBoostUntil, os.time()) + 300
        elseif key == "flash_sale" then
            p.eggs.crystal_egg = (p.eggs.crystal_egg or 0) + 2
            p.coinBoostUntil = math.max(p.coinBoostUntil, os.time()) + 600
        elseif key == "gift_vip" then
            if p.ownedPasses.vip then
                p.eggs.secret_glitch_egg = (p.eggs.secret_glitch_egg or 0) + 2
            else
                p.ownedPasses.vip = true
                require(script.Parent.PassPerks)(player, p, player.Character)
            end
        elseif key == "season_pass_premium" or key == "skip_pass_tier" then
            require(ReplicatedStorage.Games.GrowBrainrotEgg.Season).upgrade(p, key)
        else
            return
        end
        remotes.ToastMsg:FireClient(player, "Unlocked: " .. prod.label)
        PlayerState.sync(player)
    end
end
