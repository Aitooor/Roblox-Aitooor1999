--!strict
-- Tutorial (client): displays a compact, non-intrusive themed onboarding objective pill
-- at top-left (below chat, Y=120) with a dismiss button, and cleans up on completion.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local PillView = require(script.PillView)
local StateBinder = require(script.StateBinder)

local Tutorial = { Id = "Tutorial" }
local DEFINITION = { Folder = "Tutorial", Events = { "State", "Advance", "Dismiss" }, Functions = {} }

function Tutorial.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local dismissEvent = remotes.Dismiss :: RemoteEvent

    local uiState: PillView.UiState? = PillView.build(theme)

    local function teardown()
        PillView.cleanup(uiState)
        uiState = nil
    end

    if uiState then
        StateBinder.bind(uiState, stateEvent, dismissEvent, teardown)
    end

    return {
        destroy = teardown,
    }
end

function Tutorial.Destroy(_ctx: any, api: any)
    if type(api) == "table" and type(api.destroy) == "function" then
        api.destroy()
    end
end

return Tutorial
