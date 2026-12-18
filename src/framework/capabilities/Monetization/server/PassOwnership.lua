--!strict
-- PassOwnership: caches per-player game pass ownership and computes pass effects.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local PassOwnership = {}

function PassOwnership.create(catalog: any): ((Player, string) -> boolean, (Player, string) -> number)
    local passCache: { [Player]: { [number]: boolean } } = {}

    local function ownsPass(player: Player, passId: string): boolean
        local pass = catalog.Passes[passId]
        if not pass then
            return false
        end
        local cached = passCache[player]
        if cached and cached[pass.AssetId] ~= nil then
            return cached[pass.AssetId]
        end
        local ok, owns = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.AssetId)
        end)
        if not ok then
            return false
        end
        passCache[player] = cached or {}
        passCache[player][pass.AssetId] = owns
        return owns
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        passCache[player] = nil
    end)

    -- A pass bought during the session must count from that moment, not from the next
    -- one: the ownership cache only ever holds the answer, never the refusal.
    MarketplaceService.PromptGamePassPurchaseFinished:Connect(
        function(player: Player, assetId: number, purchased: boolean)
            if not purchased then
                return
            end
            local cached = passCache[player]
            if cached then
                cached[assetId] = nil
            end
        end
    )

    -- The highest value any owned pass gives to this effect, or 1 when none does,
    -- so a caller can multiply without asking whether Monetization is composed.
    local function effectValue(player: Player, effect: string): number
        local best = 1
        for _, pass in pairs(catalog.Passes) do
            if pass.Effect == effect and ownsPass(player, pass.Id) then
                best = math.max(best, pass.Value or 1)
            end
        end
        return best
    end

    return ownsPass, effectValue
end

return PassOwnership
