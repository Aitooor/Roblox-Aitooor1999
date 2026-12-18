--!strict
-- Auras (client): registers the AURAS tab in Ui and attaches procedural 3D aura FX.

local Players = game:GetService("Players")
local AuraFx = require(script.AuraFx)

local Auras = { Id = "Auras", Depends = { "Ui" } }
local DEFINITION = { Folder = "Auras", Events = { "State", "Rolled" }, Functions = { "Action" } }
local ROLL_ID = "__roll__"

local function buildRows(state: any): { any }
    local coins, cost = state.Coins or 0, state.RollCost or 25
    local list: { any } = {
        { Id = ROLL_ID, Label = "Roll Aura", Value = `{cost} coins`, Action = "buy", Enabled = coins >= cost },
    }
    for _, aura in ipairs(state.Auras or {}) do
        if aura.Owned then
            table.insert(list, {
                Id = aura.Id,
                Label = aura.Title,
                Value = if aura.Equipped then "EQUIPPED" else `{aura.Odds} · EQUIP`,
                Action = "buy",
                Enabled = true,
            })
        end
    end
    return list
end

local function findEquipped(state: any): any?
    for _, aura in ipairs(if state and state.EquippedId then state.Auras or {} else {}) do
        if aura.Id == state.EquippedId then
            return aura
        end
    end
    return nil
end

function Auras.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent, rolledEvent = remotes.State :: RemoteEvent, remotes.Rolled :: RemoteEvent
    local actionFn = remotes.Action :: RemoteFunction
    local state: any, feedback: any = nil, nil
    local fx = AuraFx.bind(Players.LocalPlayer)

    local function render()
        if not state then
            return
        end
        ui.render("auras", "AURAS", buildRows(state), function(id: string)
            local ok, payload
            if id == ROLL_ID then
                ok, payload = actionFn:InvokeServer("Roll")
            else
                ok, payload = actionFn:InvokeServer("Equip", id)
            end
            if not ok and type(payload) == "string" and feedback and type(feedback.notify) == "function" then
                feedback.notify(payload)
            end
        end)
    end
    local stateConn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        fx.setAura(findEquipped(state))
        render()
    end)
    local rolledConn = rolledEvent.OnClientEvent:Connect(function(result: any)
        if type(result) == "table" and result.Aura and feedback and type(feedback.notify) == "function" then
            feedback.notify(`Rolled {result.Aura.Title} ({result.Aura.Odds})!`)
        end
    end)
    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
        cleanup = function()
            stateConn:Disconnect()
            rolledConn:Disconnect()
            fx.clear()
        end,
    }
end

function Auras.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Auras.Destroy(_ctx: any, api: any)
    if api and type(api.cleanup) == "function" then
        api.cleanup()
    end
end

return Auras
