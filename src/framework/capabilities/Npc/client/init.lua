--!strict
-- Npc (client): listens to Npc/Interact, opens the Ui menu, and shows the NPC's
-- greeting toast via Feedback (resolved lazily in Start, never Init).

local Npc = { Id = "Npc", Depends = { "Ui" } }
local DEFINITION = { Folder = "Npc", Events = { "Interact" }, Functions = {} }

function Npc.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local feedback: any = nil
    local remotes = ctx.Remotes.client(DEFINITION)
    local interactEvent = remotes.Interact :: RemoteEvent

    local conn = interactEvent.OnClientEvent:Connect(function(payload: any)
        if type(payload) ~= "table" then
            return
        end
        if ui then
            if type(ui.open) == "function" then
                ui.open()
            end
            local openTab = payload.OpenTab or payload.openTab
            if type(ui.selectTab) == "function" and type(openTab) == "string" and openTab ~= "" then
                ui.selectTab(openTab)
            end
        end
        if feedback and type(feedback.notify) == "function" then
            local name = if type(payload.Name) == "string" and payload.Name ~= "" then payload.Name else "NPC"
            local greeting = if type(payload.Greeting) == "string" and payload.Greeting ~= ""
                then payload.Greeting
                else "Hello!"
            feedback.notify(`{name}: {greeting}`)
        end
    end)

    return {
        connection = conn,
        setFeedback = function(fb: any)
            feedback = fb
        end,
    }
end

function Npc.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback and type(api) == "table" and type(api.setFeedback) == "function" then
        api.setFeedback(feedback)
    end
end

function Npc.Destroy(_ctx: any, api: any)
    if type(api) == "table" and api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
end

return Npc
