--!strict
-- Pets (client): renders the PETS tab in Ui for buying and equipping companions.

local Pets = { Id = "Pets", Depends = { "Ui" } }
local DEFINITION = { Folder = "Pets", Events = { "State" }, Functions = { "Buy", "Equip" } }

function Pets.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local buyFunction = remotes.Buy :: RemoteFunction
    local equipFunction = remotes.Equip :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        local byId: { [string]: any } = {}
        for _, pet in ipairs(state.Pets or {}) do
            byId[pet.Id] = pet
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

    local function petById(id: string): any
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

    local function render()
        if not state then
            return
        end
        ui.render("pets", "PETS", rows(), function(id: string)
            local pet = petById(id)
            if not pet then
                return
            end
            local ok, reason
            if pet.Owned then
                ok, reason = equipFunction:InvokeServer(id)
            else
                ok, reason = buyFunction:InvokeServer(id)
            end
            if not ok and reason and feedback and type(feedback.notify) == "function" then
                feedback.notify(reason)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Pets.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Pets
