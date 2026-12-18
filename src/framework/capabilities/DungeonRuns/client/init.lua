--!strict
-- DungeonRuns (client): renders the DUNGEON tab and handles difficulty entry.

local DungeonRows = require(script.DungeonRows)

local DungeonRuns = { Id = "DungeonRuns", Depends = { "Ui" } }
local DEFINITION = { Folder = "DungeonRuns", Events = { "State", "Completed" }, Functions = { "Enter" } }

function DungeonRuns.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local completedEvent = remotes.Completed :: RemoteEvent
    local enterFn = remotes.Enter :: RemoteFunction

    local snapshot: any = nil
    local feedback: any = nil

    local function notify(msg: string)
        if feedback and type(feedback.notify) == "function" then
            feedback.notify(msg)
        end
    end

    local function render()
        ui.render("dungeon", "DUNGEON", DungeonRows.build(snapshot), function(id: string)
            local ok, reason = enterFn:InvokeServer(id)
            if ok then
                notify(`Entered {id} dungeon`)
            elseif reason then
                notify(tostring(reason))
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        snapshot = pushed
        render()
    end)

    completedEvent.OnClientEvent:Connect(function(stageId: string, reward: number, bestTime: number, isNewBest: boolean)
        local tag = if isNewBest then " (NEW BEST!)" else ""
        notify(`Cleared {stageId} in {string.format("%.1fs", bestTime)}{tag} (+{reward} coins)`)
    end)

    render()

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function DungeonRuns.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return DungeonRuns
