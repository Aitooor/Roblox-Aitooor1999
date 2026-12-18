--!strict
-- Settings (client): renders the SETTINGS tab in Ui using Action = "claim" and
-- lazily wires to ActionCamera in Start to cycle camera mode when CameraMode is toggled.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prefs = require(ReplicatedStorage.Framework.Capability.Settings.Prefs)
local View = require(script.View)

local Settings = { Id = "Settings" }
local DEFINITION = { Folder = "Settings", Events = { "State" }, Functions = { "Toggle" } }

function Settings.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local toggleFunction = remotes.Toggle :: RemoteFunction

    local state: Prefs.State? = nil
    local actionCamera: any = nil
    local feedback: any = nil

    local function render()
        if not state then
            return
        end
        ui.render("settings", "SETTINGS", View.buildRows(state), function(id: string)
            local override: any = if id == "CameraMode" then View.nextCameraOverride(actionCamera) else nil
            local ok, result = toggleFunction:InvokeServer(id, override)
            if ok and type(result) == "table" then
                state = result
                View.applyLocalEffects(result)
                if id == "CameraMode" then
                    View.syncCamera(actionCamera, result.CameraMode)
                end
                render()
            elseif not ok and type(result) == "string" and feedback and type(feedback.notify) == "function" then
                feedback.notify(result)
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        if type(pushed) ~= "table" then
            return
        end
        state = pushed
        View.applyLocalEffects(pushed)
        View.syncCamera(actionCamera, pushed.CameraMode)
        render()
    end)

    return {
        render = render,
        getState = function(): Prefs.State?
            return state
        end,
        setActionCamera = function(api: any)
            actionCamera = api
            if state then
                View.syncCamera(actionCamera, state.CameraMode)
            end
        end,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Settings.Start(ctx: any, api: any)
    local actionCamera = ctx.get("ActionCamera")
    if actionCamera then
        api.setActionCamera(actionCamera)
    end
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Settings
