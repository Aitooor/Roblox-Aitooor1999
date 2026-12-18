--!strict
-- StoreRows: formats RobuxStore snapshot items into Ui rows.

local StoreRows = {}

export type UiRow = {
    Id: string,
    Label: string,
    Value: string,
    Action: string,
    Enabled: boolean,
}

local function formatValue(item: any): string
    if item.Owned then
        return "OWNED"
    end
    local price = `R$ {item.Robux or 0}`
    local totalCoins = item.TotalCoins or 0
    if totalCoins <= 0 then
        return price
    end
    local bonus = item.BonusPercent or 0
    if bonus > 0 then
        return `{price} · +{totalCoins} coins (+{bonus}%)`
    end
    return `{price} · +{totalCoins} coins`
end

function StoreRows.build(state: any): { UiRow }
    local rows: { UiRow } = {}
    if type(state) ~= "table" or type(state.Items) ~= "table" then
        return rows
    end
    for _, item in ipairs(state.Items) do
        local badge = if type(item.Badge) == "string" and item.Badge ~= "" then `[{item.Badge}] ` else ""
        table.insert(rows, {
            Id = item.Id,
            Label = `{badge}{item.Title}`,
            Value = formatValue(item),
            Action = "buy",
            Enabled = item.CanPurchase == true,
        })
    end
    return rows
end

return StoreRows
