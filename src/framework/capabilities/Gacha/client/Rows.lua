--!strict
-- Builds the GACHA tab row list from replicated gacha state.

local Rows = {}

function Rows.build(state: any): { any }
    local list: { any } = {}
    local coins = state.Coins or 0
    local cost = state.Cost or 50
    local pity = state.Pity or 0
    local threshold = state.PityThreshold or 10
    local pityRarity = state.PityRarity or "Epic"

    table.insert(list, {
        Id = "gacha_roll",
        Label = `ROLL ({cost} coins)`,
        Value = `Pity {pity}/{threshold} ({pityRarity}+)`,
        Action = "buy",
        Enabled = coins >= cost,
    })

    for _, entry in ipairs(state.Percentages or {}) do
        local pct = string.format("%.1f%%", entry.Percent or 0)
        table.insert(list, {
            Id = `odds_{string.lower(entry.Rarity)}`,
            Label = `{entry.Rarity} Odds`,
            Value = pct,
            Action = "none",
            Enabled = false,
        })
    end

    return list
end

return Rows
