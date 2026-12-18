--!strict
-- TreasureChest (client): registers CHESTS tab in Ui (if present) and plays ChestFx + toast on Opened.

local ChestFx = require(script.ChestFx)

local TreasureChest = { Id = "TreasureChest" }
local DEFINITION = { Folder = "TreasureChest", Events = { "State", "Opened" }, Functions = { "Open" } }

function TreasureChest.Init(ctx: any): any
    local ui: any = nil
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local openedEvent = remotes.Opened :: RemoteEvent
    local openFunction = remotes.Open :: RemoteFunction

    local state: any = nil
    local feedback: any = nil
    local fx = ChestFx.new()

    local function buildRows(): { any }
        local rows: { any } = {}
        local pityMap = if type(state.Pity) == "table" then state.Pity else {}
        for _, chest in ipairs(state.Chests or {}) do
            local pity = pityMap[chest.Id] or 0
            local status = if chest.CanOpen
                then `{chest.Cost} Coins (Pity {pity}/{chest.PityThreshold})`
                elseif chest.Reason == "cooldown" then `Cooldown: {chest.Remaining}s`
                else `Need {chest.Cost} Coins`
            table.insert(rows, {
                Id = chest.Id,
                Label = chest.Label,
                Value = status,
                Action = "buy",
                Enabled = chest.CanOpen == true,
            })
        end
        return rows
    end

    local function render()
        if not ui or not state then
            return
        end
        ui.render("chests", "CHESTS", buildRows(), function(chestId: string)
            local ok, payload = openFunction:InvokeServer(chestId)
            if not ok and type(payload) == "string" and feedback and type(feedback.notify) == "function" then
                feedback.notify(payload)
            end
        end)
    end

    local stateConn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)
    local openedConn = openedEvent.OnClientEvent:Connect(function(payload: any)
        if type(payload) ~= "table" then
            return
        end
        fx.play(payload)
        if feedback and type(feedback.notify) == "function" then
            feedback.notify(`{payload.Label} Chest: +{payload.RewardCoins} Coins!`)
        end
    end)

    return {
        render = render,
        fx = fx,
        conns = { stateConn, openedConn },
        setFeedback = function(api: any)
            feedback = api
        end,
        setUi = function(api: any)
            ui = api
        end,
    }
end

function TreasureChest.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
    local ui = ctx.get("Ui")
    if ui then
        api.setUi(ui)
        api.render()
    end
end

function TreasureChest.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.conns or {}) do
        conn:Disconnect()
    end
    if api.fx then
        api.fx.destroy()
    end
end

return TreasureChest
