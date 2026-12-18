--!strict
-- Inventory (client): renders the INVENTORY tab in Ui for equipping and unequipping items.

local Rows = require(script.Rows)

local Inventory = { Id = "Inventory", Depends = { "Ui" } }
local DEFINITION = { Folder = "Inventory", Events = { "State" }, Functions = { "Equip" } }

function Inventory.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local equipFunction = remotes.Equip :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function onAction(id: string)
        local item = Rows.findItemById(state, id)
        if not item or not item.Owned then
            return
        end
        local action = if item.Equipped then "unequip" else "equip"
        local ok, reason = equipFunction:InvokeServer({ Action = action, Id = id })
        if not ok and reason and feedback and type(feedback.notify) == "function" then
            feedback.notify(reason)
        end
    end

    local function render()
        if not state then
            return
        end
        ui.render("inventory", "INVENTORY", Rows.build(state), onAction)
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

function Inventory.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Inventory
