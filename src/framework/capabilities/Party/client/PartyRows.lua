--!strict
-- PartyRows: builds Ui tab rows for the Party client capability.

local PartyRows = {}

function PartyRows.build(state: any): { any }
    local rows: { any } = {}
    local bonusPct = if type(state.BonusPercent) == "number" then state.BonusPercent else 0
    local maxSize = if type(state.MaxSize) == "number" then state.MaxSize else 4

    table.insert(rows, {
        Id = "status",
        Label = "Squad Bonus",
        Value = `+{bonusPct}% BONUS`,
        Action = "none",
        Enabled = false,
    })

    if type(state.PartyId) == "string" then
        local members = if type(state.Members) == "table" then state.Members else {}
        for _, member in ipairs(members) do
            local role = if member.Id == state.LeaderId then "Leader" else "Member"
            table.insert(rows, {
                Id = `member:{member.Id}`,
                Label = tostring(member.Name),
                Value = role,
                Action = "none",
                Enabled = false,
            })
        end
        table.insert(rows, {
            Id = "leave",
            Label = "Leave Party",
            Value = `{#members}/{maxSize}`,
            Action = "buy",
            Enabled = true,
        })
        return rows
    end

    table.insert(rows, {
        Id = "create",
        Label = "Create Party",
        Value = `Up to {maxSize} players`,
        Action = "buy",
        Enabled = true,
    })

    local parties = if type(state.Parties) == "table" then state.Parties else {}
    for _, party in ipairs(parties) do
        local count = if type(party.MemberCount) == "number" then party.MemberCount else 0
        local cap = if type(party.MaxSize) == "number" then party.MaxSize else maxSize
        table.insert(rows, {
            Id = `join:{party.Id}`,
            Label = `Join {party.Id}`,
            Value = `{count}/{cap}`,
            Action = "buy",
            Enabled = count < cap,
        })
    end

    return rows
end

return PartyRows
