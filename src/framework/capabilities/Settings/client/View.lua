--!strict
-- Pure view/effect helpers for Settings (client): row formatting, Lighting shadows, and camera sync.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prefs = require(ReplicatedStorage.Framework.Capability.Settings.Prefs)

local View = {}

function View.applyLocalEffects(state: Prefs.State)
    pcall(function()
        Lighting.GlobalShadows = not state.LowGraphics
    end)
end

function View.buildRows(state: Prefs.State?): { any }
    if not state then
        return {}
    end
    local list: { any } = {}
    for _, key in ipairs(Prefs.ORDER) do
        table.insert(list, {
            Id = key,
            Label = Prefs.LABELS[key],
            Value = Prefs.formatValue(state, key),
            Action = "claim",
            Enabled = true,
        })
    end
    return list
end

function View.syncCamera(actionCamera: any, mode: string)
    if actionCamera and type(actionCamera.setMode) == "function" then
        actionCamera.setMode(mode)
    end
end

function View.nextCameraOverride(actionCamera: any): any
    if not actionCamera or type(actionCamera.getMode) ~= "function" then
        return nil
    end
    local currentMode = actionCamera.getMode()
    local allowed = if type(actionCamera.spec) == "table" then actionCamera.spec.CycleModes else nil
    return Prefs.nextCameraMode(currentMode, allowed)
end

return View
