--!strict
-- Mounts (client): registers the RIDES tab in Ui with buyable/equippable mounts.

local Mounts = { Id = "Mounts", Depends = { "Ui" } }
local DEFINITION = { Folder = "Mounts", Events = { "State" }, Functions = { "Equip" } }

function Mounts.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local equipFn = remotes.Equip :: RemoteFunction

    local state: any = nil
    local feedback: any = nil

    local function rows(): { any }
        local list: { any } = {}
        local coins = state.Coins or 0
        for _, mount in ipairs(state.Mounts or {}) do
            local label = if mount.Equipped
                then "EQUIPPED"
                elseif mount.Owned then "OWNED · EQUIP"
                else `{mount.Cost} coins`
            table.insert(list, {
                Id = mount.Id,
                Label = mount.Title,
                Value = label,
                Action = "buy",
                Enabled = mount.Owned or coins >= mount.Cost,
            })
        end
        return list
    end

    local function render()
        if not state then
            return
        end
        ui.render("rides", "RIDES", rows(), function(id: string)
            local ok, reason = equipFn:InvokeServer(id)
            if not ok and reason and feedback and type(feedback.notify) == "function" then
                feedback.notify(reason)
            end
        end)
    end

    local conn = stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return {
        render = render,
        setFeedback = function(api: any)
            feedback = api
        end,
        cleanup = function()
            conn:Disconnect()
        end,
    }
end

function Mounts.Start(ctx: any, api: any)
    local feedback = ctx.get("Feedback")
    if feedback then
        api.setFeedback(feedback)
    end
end

function Mounts.Destroy(_ctx: any, api: any)
    if api and type(api.cleanup) == "function" then
        api.cleanup()
    end
end

return Mounts
