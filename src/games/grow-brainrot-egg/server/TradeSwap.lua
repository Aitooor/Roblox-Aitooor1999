--!strict
-- Executes an atomic 1-for-1 creature swap between two players.

local CreatureSpawn = require(script.Parent.CreatureSpawn)
local PlayerState = require(script.Parent.PlayerState)
local PlayerTypes = require(script.Parent.PlayerTypes)

return function(
    from: Player,
    to: Player,
    fromIdx: number,
    toIdx: number,
    expectedOffer: PlayerTypes.CreatureEntry,
    tradeId: string,
    remotes: { [string]: RemoteEvent }
): boolean
    local pFrom, pTo = PlayerState.get(from), PlayerState.get(to)
    if pFrom.hasPaidCurrency or pTo.hasPaidCurrency then
        local policy = require(script.Parent.PurchasePolicy)
        if not policy.tradeAllowed(from) or not policy.tradeAllowed(to) then
            return false
        end
    end
    local fromC, toC = pFrom.creatures[fromIdx], pTo.creatures[toIdx]
    if fromC ~= expectedOffer or not toC then
        return false
    end
    pFrom.creatures[fromIdx], pTo.creatures[toIdx] = toC, fromC
    pFrom.collection[toC.creatureId] = true
    pTo.collection[fromC.creatureId] = true
    CreatureSpawn.refresh(from, pFrom.creatures)
    CreatureSpawn.refresh(to, pTo.creatures)
    PlayerState.sync(from)
    PlayerState.sync(to)
    remotes.TradeAction:FireClient(from, "completed", { tradeId = tradeId })
    remotes.TradeAction:FireClient(to, "completed", { tradeId = tradeId })
    remotes.ToastMsg:FireClient(from, "⇄ Trade completed!")
    remotes.ToastMsg:FireClient(to, "⇄ Trade completed!")
    return true
end
