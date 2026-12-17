--!strict
-- SpinWheel (client): renders the SPIN tab in Ui with a "claim" row to spin the wheel.

local SpinWheel = { Id = "SpinWheel" }
local DEFINITION = { Folder = "SpinWheel", Events = { "State" }, Functions = { "Spin" } }

function SpinWheel.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local spinFunction = remotes.Spin :: RemoteFunction

    local state: any = nil

    local function rows(): { any }
        local ready = state.Ready == true
        local remaining = state.Remaining or 0
        return {
            {
                Id = "spin",
                Label = "Prize Wheel",
                Value = if ready then "Ready to spin!" else `Cooldown: {remaining}s`,
                Action = "claim",
                Enabled = ready,
            },
        }
    end

    local function render()
        if not state then
            return
        end
        ui.render("spin", "SPIN", rows(), function()
            spinFunction:InvokeServer()
        end)
    end

    stateEvent.OnClientEvent:Connect(function(pushed: any)
        state = pushed
        render()
    end)

    return { render = render }
end

return SpinWheel
