--!strict
-- GiftRows: formats GiftShop state into Ui rows.

local GiftRows = {}

export type UiRow = { Id: string, Label: string, Value: string, Action: string, Enabled: boolean }

GiftRows.TARGET_ID = "__target"

function GiftRows.pickTarget(state: any, currentId: number?): (number?, string)
    local list = if type(state) == "table" and type(state.Recipients) == "table" then state.Recipients else {}
    if #list == 0 then
        return nil, "nobody else here"
    end
    local index = 0
    for i, entry in ipairs(list) do
        if entry.UserId == currentId then
            index = i
        end
    end
    local nextEntry = list[(index % #list) + 1]
    return nextEntry.UserId, nextEntry.Name
end

function GiftRows.build(state: any, targetName: string?): { UiRow }
    local rows: { UiRow } = {}
    if type(state) ~= "table" or type(state.Items) ~= "table" then
        return rows
    end
    table.insert(rows, {
        Id = GiftRows.TARGET_ID,
        Label = "Gift to",
        Value = `{targetName or "tap to choose"}`,
        Action = "buy",
        Enabled = #state.Recipients > 0,
    })
    for _, item in ipairs(state.Items) do
        local badge = if item.Badge ~= "" then `[{item.Badge}] ` else ""
        table.insert(rows, {
            Id = item.Id,
            Label = `{badge}{item.Title}`,
            Value = `R$ {item.Robux} · +{item.RewardCoins} coins`,
            Action = "buy",
            Enabled = targetName ~= nil,
        })
    end
    return rows
end

return GiftRows
