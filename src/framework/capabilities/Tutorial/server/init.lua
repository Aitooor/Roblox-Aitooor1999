--!strict
-- Tutorial (server): tracks each player's onboarding step in Persistence and pushes
-- Tutorial/State to the client on load, advance, or dismiss.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Steps = require(ReplicatedStorage.Framework.Capability.Tutorial.Steps)

local Tutorial = { Id = "Tutorial", Depends = { "Persistence" } }
local DEFINITION = { Folder = "Tutorial", Events = { "State", "Advance", "Dismiss" }, Functions = {} }

local STEP_COUNTER = "tutorial_step"
local DISMISSED_REWARD = "tutorial_dismissed"

function Tutorial.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local steps = Steps.normalise(ctx.Config)

    local remotes = ctx.Remotes.server(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local advanceEvent = remotes.Advance :: RemoteEvent
    local dismissEvent = remotes.Dismiss :: RemoteEvent

    local function progressFor(player: Player): Steps.Progress
        local profile = persistence.get(player)
        local completedCount = profile.stats[STEP_COUNTER] or 0
        local dismissed = persistence.hasReward(player, DISMISSED_REWARD)
        return Steps.evaluate(steps, completedCount, dismissed)
    end

    local function push(player: Player)
        local progress = progressFor(player)
        local step = progress.Step
        stateEvent:FireClient(player, {
            StepIndex = progress.CurrentIndex,
            Total = progress.Total,
            StepId = if step then step.Id else "",
            Title = if step then step.Title else "",
            Description = if step then step.Description else "",
            Completed = progress.Completed,
            Dismissed = progress.Dismissed,
        })
    end

    local function advance(player: Player, stepId: string?): Steps.Progress
        local profile = persistence.get(player)
        local currentCount = profile.stats[STEP_COUNTER] or 0
        local nextCount = Steps.advance(steps, currentCount, stepId)
        if nextCount ~= currentCount then
            persistence.setCounter(player, STEP_COUNTER, nextCount)
        end
        push(player)
        return progressFor(player)
    end

    local function dismiss(player: Player)
        if not persistence.hasReward(player, DISMISSED_REWARD) then
            persistence.markReward(player, DISMISSED_REWARD)
        end
        push(player)
    end

    local loadedConn = persistence.loaded:connect(function(player: Player)
        push(player)
    end)

    local advanceConn = advanceEvent.OnServerEvent:Connect(function(player: Player, stepId: any)
        if stepId ~= nil and type(stepId) ~= "string" then
            return
        end
        advance(player, stepId)
    end)

    local dismissConn = dismissEvent.OnServerEvent:Connect(function(player: Player)
        dismiss(player)
    end)

    return {
        advance = advance,
        dismiss = dismiss,
        push = push,
        progressFor = progressFor,
        connections = { loadedConn, advanceConn, dismissConn },
    }
end

function Tutorial.Destroy(_ctx: any, api: any)
    if type(api) ~= "table" or type(api.connections) ~= "table" then
        return
    end
    for _, conn in ipairs(api.connections) do
        if (type(conn) == "table" and type(conn.Disconnect) == "function") or typeof(conn) == "RBXScriptConnection" then
            conn:Disconnect()
        end
    end
    api.connections = {}
end

return Tutorial
