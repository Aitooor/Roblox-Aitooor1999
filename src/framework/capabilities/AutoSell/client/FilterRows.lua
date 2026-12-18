--!strict
-- AutoSell (client rows): formats filter state into Ui toggle rows.

local FilterRows = {}

function FilterRows.build(state: any): { any }
    local rows: { any } = {
        {
            id = "toggle_enabled",
            label = "Auto-Sell Loot",
            sublabel = if state.Enabled then "Active on new drops" else "Paused",
            badge = if state.Enabled then "ON" else "OFF",
        },
        {
            id = "toggle_keep_locked",
            label = "Protect Locked Items",
            sublabel = "Never auto-sell locked loot",
            badge = if state.KeepLocked then "ON" else "OFF",
        },
    }

    local order: { string } = if type(state.Order) == "table"
        then state.Order
        else { "Common", "Uncommon", "Rare", "Epic", "Legendary" }
    local rarities = if type(state.Rarities) == "table" then state.Rarities else {}

    for _, rarity in ipairs(order) do
        local on = rarities[rarity] == true
        table.insert(rows, {
            id = "rarity_" .. rarity,
            label = "Sell " .. rarity,
            sublabel = if on then "Auto-sell enabled" else "Keep in bag",
            badge = if on then "SELL" else "KEEP",
        })
    end

    return rows
end

return FilterRows
