--!strict
-- Apply a fixed receipt once, including after a retry in the same profile.
return function(profile: any, receiptId: string, amount: number): boolean
    if profile.ledger.receipts[receiptId] then
        return false
    end
    profile.ledger.receipts[receiptId] = true
    profile.coins += amount
    profile.totalEarned += amount
    profile.fallbackUses = (profile.fallbackUses or 0) + 1
    profile.hasPaidCurrency = true
    return true
end
