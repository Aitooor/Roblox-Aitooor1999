--!strict
-- Clans (client): registers the CLANS tab in Ui to join, switch, or leave a clan.

local Clans = { Id = "Clans" }
local DEFINITION = { Folder = "Clans", Events = { "State" }, Functions = { "Join", "Leave" } }
local LEAVE_ID = "__leave__"

function Clans.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local joinFunction = remotes.Join :: RemoteFunction
    local leaveFunction = remotes.Leave :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local counts = if type(state.Counts) == "table" then state.Counts else {}
        for _, group in ipairs(state.Groups or {}) do
            local isMember = state.GroupId == group.Id
            local count = counts[group.Id] or 0
            table.insert(list, {
                Id = group.Id,
                Label = group.Name,
                Value = if isMember then `Joined ({count})` else `{count} members`,
                Action = "claim",
                Enabled = not isMember,
            })
        end
        if type(state.GroupId) == "string" then
            table.insert(list, {
                Id = LEAVE_ID,
                Label = "Leave Clan",
                Value = `Current: {state.GroupId}`,
                Action = "claim",
                Enabled = true,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("clans", "CLANS", rows(), function(id: string)
            local ok, reason
            if id == LEAVE_ID then
                ok, reason = leaveFunction:InvokeServer()
            else
                ok, reason = joinFunction:InvokeServer(id)
            end
            if feedback and type(feedback.notify) == "function" then
                if ok then
                    feedback.notify(if id == LEAVE_ID then "Left clan" else `Joined {id}`)
                elseif reason then
                    feedback.notify(reason)
                end
            end
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
    }
end

function Clans.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

return Clans
