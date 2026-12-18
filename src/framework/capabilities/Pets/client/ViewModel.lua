--!strict
-- Pure view-model helpers for transforming Pets state into UI rows.

local ViewModel = {}

function ViewModel.buildRows(state: any): { any }
    local list: { any } = {}
    local coins = state.Coins or 0
    for _, pet in ipairs(state.Pets or {}) do
        local value: string
        local action: string
        local enabled: boolean
        if pet.Equipped then
            value = "EQUIPPED"
            action = "none"
            enabled = false
        elseif pet.Owned then
            value = "OWNED · EQUIP"
            action = "claim"
            enabled = true
        else
            value = `{pet.Price} coins`
            action = "buy"
            enabled = coins >= pet.Price
        end
        table.insert(list, {
            Id = pet.Id,
            Label = pet.Name,
            Value = value,
            Action = action,
            Enabled = enabled,
        })
    end
    return list
end

function ViewModel.findPet(state: any, id: string): any
    if not state then
        return nil
    end
    for _, pet in ipairs(state.Pets or {}) do
        if pet.Id == id then
            return pet
        end
    end
    return nil
end

return ViewModel
