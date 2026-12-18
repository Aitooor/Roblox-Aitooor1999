--!strict
-- Pets (client): renders the PETS tab in Ui for buying and equipping companions.

local ViewModel = require(script.ViewModel)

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

    local function render()
        if not state then
            return
        end
        ui.render("pets", "PETS", ViewModel.buildRows(state), function(id: string)
            local pet = ViewModel.findPet(state, id)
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
