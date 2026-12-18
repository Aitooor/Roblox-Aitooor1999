--!strict
-- Gacha (client): renders the GACHA tab in Ui with visible odds and a themed reveal modal.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local RevealModal = require(script.RevealModal)
local Rows = require(script.Rows)

local Gacha = { Id = "Gacha", Depends = { "Ui" } }
local DEFINITION = { Folder = "Gacha", Events = { "State", "Result" }, Functions = { "Roll" } }

function Gacha.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local resultEvent = remotes.Result :: RemoteEvent
    local rollFunction = remotes.Roll :: RemoteFunction

    local state: any = nil
    local feedback: any = nil
    local modal = RevealModal.new(theme)

    local function render()
        if not state then
            return
        end
        ui.render("gacha", "GACHA", Rows.build(state), function(id: string)
            if id ~= "gacha_roll" then
                return
            end
            local ok, payload = rollFunction:InvokeServer()
            if not ok and type(payload) == "string" and feedback and type(feedback.notify) == "function" then
                feedback.notify(payload)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    resultEvent.OnClientEvent:Connect(function(result: any)
        if type(result) == "table" then
            modal.show(result)
        end
    end)

    return {
        render = render,
        closeModal = modal.close,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Gacha.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Gacha.Destroy(_ctx: any, api: any)
    if api and type(api.closeModal) == "function" then
        api.closeModal()
    end
end

return Gacha
