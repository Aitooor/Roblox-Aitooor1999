--!strict
-- AutoSell (client): renders the AUTO-SELL tab in Ui with rarity and lock toggles.

local FilterRows = require(script.FilterRows)

local AutoSell = { Id = "AutoSell" }
local DEFINITION = { Folder = "AutoSell", Events = { "State", "Sold" }, Functions = { "Action" } }

function AutoSell.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local soldEvent = remotes.Sold :: RemoteEvent
    local actionFunction = remotes.Action :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function handleRow(id: string)
        if id == "toggle_enabled" then
            actionFunction:InvokeServer("ToggleEnabled")
        elseif id == "toggle_keep_locked" then
            actionFunction:InvokeServer("ToggleKeepLocked")
        elseif string.sub(id, 1, 7) == "rarity_" then
            actionFunction:InvokeServer("ToggleRarity", string.sub(id, 8))
        end
    end

    local function render()
        if state then
            ui.render("autosell", "AUTO-SELL", FilterRows.build(state), handleRow)
        end
    end

    local stateConn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        if type(pushed) == "table" then
            state = pushed
            render()
        end
    end)

    local soldConn = soldEvent.OnClientEvent:Connect(function(info: any)
        if feedback and type(feedback.notify) == "function" and type(info) == "table" then
            feedback.notify(
                string.format(
                    "Auto-sold %s (+%d %s)",
                    tostring(info.Rarity),
                    tonumber(info.Value) or 0,
                    tostring(info.Currency or "Coins")
                )
            )
        end
    end)

    return {
        render = render,
        getConfig = function(): any
            return state
        end,
        setFeedback = function(api: any)
            feedback = api
        end,
        connections = { stateConn, soldConn } :: { any },
    }
end

function AutoSell.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function AutoSell.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        if type(conn.Disconnect) == "function" then
            conn:Disconnect()
        end
    end
    table.clear(api.connections)
end

return AutoSell
