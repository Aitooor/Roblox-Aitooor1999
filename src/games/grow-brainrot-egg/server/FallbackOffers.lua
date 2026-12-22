--!strict
local market = game:GetService("MarketplaceService")
local packs = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.FallbackPacks)
local LocalePack = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local policy = require(script.Parent.PurchasePolicy)
local state = require(script.Parent.PlayerState)
local Offers = {}
local pending: { [Player]: any } = setmetatable({}, { __mode = "k" }) :: any
local prompting: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

function Offers.send(player: Player, remotes: any, id: string, label: string, cost: number, direct: boolean?)
    local p = state.get(player)
    local pack = packs.quote(if direct then cost else math.max(0, cost - p.coins), p.fallbackUses or 0, game.GameId)
    if not pack then
        return
    end
    pending[player] = { cost = cost, pack = pack, direct = direct == true }
    remotes.RobuxPrompt:FireClient(player, {
        itemId = id,
        label = label,
        coinCost = cost,
        fallback = true,
        direct = direct == true,
        amount = pack.amount,
        tier = pack.tier,
        productId = pack.productId,
    })
end

function Offers.prompt(player: Player, remotes: any)
    local offer = pending[player]
    if not offer or prompting[player] or not policy.randomAllowed(player) then
        remotes.ToastMsg:FireClient(player, LocalePack.t(state.locale(player), "toast_purchase_unavail"))
        return
    end
    local p = state.get(player)
    local current = packs.quote(
        if offer.direct then offer.cost else math.max(0, offer.cost - p.coins),
        p.fallbackUses or 0,
        game.GameId
    )
    if not current or current.productId <= 0 or current.productId ~= offer.pack.productId then
        remotes.ToastMsg:FireClient(player, LocalePack.t(state.locale(player), "toast_refresh_offer"))
        return
    end
    prompting[player] = current.productId
    local ok = pcall(market.PromptProductPurchase, market, player, current.productId)
    if not ok then
        prompting[player] = nil
        remotes.ToastMsg:FireClient(player, LocalePack.t(state.locale(player), "toast_purchase_unavail"))
    end
end

function Offers.selectPack(player: Player, remotes: any, amount: number)
    for _, pack in packs.list(state.get(player).fallbackUses or 0, game.GameId) do
        if pack.amount == amount and pack.productId > 0 then
            Offers.send(player, remotes, "coins_pack", "coins_pack", amount, true)
            return
        end
    end
end

function Offers.finished(userId: number, product: number, purchased: boolean)
    local player = game:GetService("Players"):GetPlayerByUserId(userId)
    if player and prompting[player] == product and not purchased then
        prompting[player] = nil
    end
end

function Offers.delivered(player: Player)
    prompting[player], pending[player] = nil, nil
end

game:GetService("Players").PlayerRemoving:Connect(function(player)
    pending[player], prompting[player] = nil, nil
end)
return Offers
