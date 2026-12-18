--!strict
-- Enchants (client): renders the ENCHANT tab in Ui with reroll and lock-toggle rows.

local EnchantRows = require(script.EnchantRows)

local Enchants = { Id = "Enchants" }
local DEFINITION = { Folder = "Enchants", Events = { "State", "Rolled" }, Functions = { "Action" } }

function Enchants.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local rolledEvent = remotes.Rolled :: RemoteEvent
    local actionFunction = remotes.Action :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function handleRow(id: string)
        if id == "reroll" then
            local ok, reason = actionFunction:InvokeServer("Reroll")
            if not ok and reason and feedback and type(feedback.notify) == "function" then
                feedback.notify(reason)
            end
        elseif string.sub(id, 1, 5) == "slot_" then
            local slotIndex = tonumber(string.sub(id, 6))
            if slotIndex then
                local ok, reason = actionFunction:InvokeServer("ToggleLock", slotIndex)
                if not ok and reason and feedback and type(feedback.notify) == "function" then
                    feedback.notify(reason)
                end
            end
        end
    end

    local function render()
        if not state then
            return
        end
        ui.render("enchant", "ENCHANT", EnchantRows.build(state), handleRow)
    end

    local stateConn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    local rolledConn = rolledEvent.OnClientEvent:Connect(function()
        if feedback and type(feedback.notify) == "function" then
            feedback.notify("Enchants rerolled!")
        end
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
        connections = { stateConn, rolledConn } :: { any },
    }
end

function Enchants.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Enchants.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        end
    end
    table.clear(api.connections)
end

return Enchants
