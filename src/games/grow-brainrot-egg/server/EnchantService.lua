--!strict
-- Server-authoritative pickaxe enchanting roll handler.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local PlayerState = require(script.Parent.PlayerState)

local EnchantService = {}

function EnchantService.start(remotes: { [string]: RemoteEvent }, announceFn: ((string, string, string) -> ())?)
    remotes.RollEnchant.OnServerEvent:Connect(function(player: Player)
        local p: any = PlayerState.get(player)
        if not p then
            return
        end
        if p.hasPaidCurrency and not require(script.Parent.PurchasePolicy).randomAllowed(player) then
            remotes.ToastMsg:FireClient(player, LocalePack.t(PlayerState.locale(player), "toast_paid_random"))
            return
        end
        local cost = EnchantRules.rollCost(p.rebirths or 0)
        if (p.coins or 0) < cost then
            require(script.Parent.FallbackOffers).send(player, remotes, "enchant", "enchant_roll", cost)
            return
        end
        p.coins -= cost
        require(script.Parent.AnalyticsHub).coinSink(player, cost, p.coins, nil, "enchant")
        local rolled = EnchantRules.roll(math.random)
        p.toolEnchant = rolled.id
        remotes.ToastMsg:FireClient(player, `✨ Enchanted: {rolled.label}!`)
        if rolled.id == "cosmic" then
            local msg = `{player.DisplayName} rolled COSMIC enchant!`
            if announceFn then
                announceFn("mythic", "COSMIC ENCHANT!", msg)
            elseif remotes.GlobalAnnounce then
                remotes.GlobalAnnounce:FireAllClients("mythic", "COSMIC ENCHANT!", msg)
            end
        end
        PlayerState.sync(player)
    end)
end

return EnchantService
