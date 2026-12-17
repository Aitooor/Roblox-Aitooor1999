--!strict
-- Settings (client): renders the SETTINGS tab in Ui using Action = "claim" and
-- lazily wires to ActionCamera in Start to cycle camera mode when CameraMode is toggled.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prefs = require(ReplicatedStorage.Framework.Capability.Settings.Prefs)

local Settings = { Id = "Settings" }
local DEFINITION = { Folder = "Settings", Events = { "State" }, Functions = { "Toggle" } }

local function applyLocalEffects(state: Prefs.State)
    pcall(function()
        Lighting.GlobalShadows = not state.LowGraphics
    end)
end

function Settings.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local toggleFunction = remotes.Toggle :: RemoteFunction

    local state: Prefs.State? = nil
    local actionCamera: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local current = state
        if not current then
            return {}
        end
        local list: { any } = {}
        for _, key in ipairs(Prefs.ORDER) do
            table.insert(list, {
                Id = key,
                Label = Prefs.LABELS[key],
                Value = Prefs.formatValue(current, key),
                Action = "claim",
                Enabled = true,
            })
        end
        return list
    end

    local function syncCamera(mode: string)
        if actionCamera and type(actionCamera.setMode) == "function" then
            actionCamera.setMode(mode)
        end
    end

    local function render()
        if not state then
            return
        end
        ui.render("settings", "SETTINGS", rows(), function(id: string)
            local override: any = nil
            if id == "CameraMode" and actionCamera and type(actionCamera.getMode) == "function" then
                local currentMode = actionCamera.getMode()
                local allowed = if type(actionCamera.spec) == "table" then actionCamera.spec.CycleModes else nil
                override = Prefs.nextCameraMode(currentMode, allowed)
            end

            local ok, result = toggleFunction:InvokeServer(id, override)
            if ok and type(result) == "table" then
                state = result
                applyLocalEffects(result)
                if id == "CameraMode" then
                    syncCamera(result.CameraMode)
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
        applyLocalEffects(pushed)
        syncCamera(pushed.CameraMode)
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
                syncCamera(state.CameraMode)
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
