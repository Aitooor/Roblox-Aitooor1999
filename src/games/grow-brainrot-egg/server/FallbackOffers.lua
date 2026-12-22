--!strict
local market = game:GetService("MarketplaceService")
local packs = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.FallbackPacks)
local policy = require(script.Parent.PurchasePolicy)
local state = require(script.Parent.PlayerState)
local Offers = {}
local pending: { [Player]: any } = setmetatable({}, { __mode = "k" }) :: any
local prompting: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any

function Offers.send(player: Player, remotes: any, id: string, label: string, cost: number)
    local p = state.get(player)
    local pack = packs.quote(math.max(0, cost - p.coins), p.fallbackUses or 0, game.GameId)
    if not pack then
        return
    end
    pending[player] = { cost = cost, pack = pack }
    remotes.RobuxPrompt:FireClient(player, {
        itemId = id,
        label = label,
        coinCost = cost,
        fallback = true,
        amount = pack.amount,
        tier = pack.tier,
        productId = pack.productId,
    })
end

function Offers.prompt(player: Player, remotes: any)
    local offer = pending[player]
    if not offer or prompting[player] or not policy.randomAllowed(player) then
        remotes.ToastMsg:FireClient(player, "This purchase is currently unavailable.")
        return
    end
    local p = state.get(player)
    local current = packs.quote(math.max(0, offer.cost - p.coins), p.fallbackUses or 0, game.GameId)
    if not current or current.productId <= 0 or current.productId ~= offer.pack.productId then
        remotes.ToastMsg:FireClient(player, "Please refresh the purchase offer.")
        return
    end
    prompting[player] = current.productId
    market:PromptProductPurchase(player, current.productId)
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
