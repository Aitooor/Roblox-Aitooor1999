--!strict
local Ledger = require(game.ReplicatedStorage.Framework.Capability.ReceiptLedger.Reservation)
local State = require(script.Parent.PlayerState)
local busy: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

return function(player: Player, info: any, item: any, fulfill: any, remotes: any)
    local retry = Enum.ProductPurchaseDecision.NotProcessedYet
    local p = State.peek(player)
    if not p or busy[player] then
        return retry
    end
    busy[player] = true
    local granted = false
    local ok, saved = pcall(function()
        if not p.ledger.receipts[info.PurchaseId] then
            if not fulfill(player, item.key) then
                return false
            end
            Ledger.grantReceipt(p.ledger, info.PurchaseId, item.key)
            if item.key == "secret_egg_pack" or item.key == "spins_x5" then
                p.hasPaidCurrency = true
            end
            granted = true
        end
        return State.save(player)
    end)
    busy[player] = nil
    if not ok or not saved then
        return retry
    end
    pcall(function()
        if granted then
            remotes.ToastMsg:FireClient(player, "Unlocked: " .. item.label)
        end
        State.sync(player)
    end)
    return Enum.ProductPurchaseDecision.PurchaseGranted
end
