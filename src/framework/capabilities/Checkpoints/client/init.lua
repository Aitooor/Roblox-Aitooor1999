--!strict
-- Checkpoints (client): renders the COURSE tab in Ui with Action = "none" rows.

local Checkpoints = { Id = "Checkpoints" }
local DEFINITION = { Folder = "Checkpoints", Events = { "State" }, Functions = {} }

type CourseState = { current: number, total: number, laps: number, ratio: number }

function Checkpoints.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local stateEvent = ctx.Remotes.client(DEFINITION).State :: RemoteEvent
    local state: CourseState = { current = 0, total = 4, laps = 0, ratio = 0 }
    local connections: { RBXScriptConnection } = {}

    local function render()
        local pct = math.floor(state.ratio * 100 + 0.5)
        local rows = {
            {
                Id = "course_gate",
                Label = "Current Gate",
                Value = `{state.current}/{state.total}`,
                Action = "none",
                Enabled = false,
            },
            { Id = "course_progress", Label = "Course Progress", Value = `{pct}%`, Action = "none", Enabled = false },
            {
                Id = "course_laps",
                Label = "Laps Completed",
                Value = tostring(state.laps),
                Action = "none",
                Enabled = false,
            },
        }
        ui.render("course", "COURSE", rows, function() end)
    end

    render()

    table.insert(
        connections,
        stateEvent.OnClientEvent:Connect(function(payload: any)
            if type(payload) ~= "table" then
                return
            end
            state.current = if type(payload.current) == "number" then payload.current else state.current
            state.total = if type(payload.total) == "number" then payload.total else state.total
            state.laps = if type(payload.laps) == "number" then payload.laps else state.laps
            state.ratio = if type(payload.ratio) == "number" then payload.ratio else state.ratio
            render()
        end)
    )

    return { connections = connections, render = render }
end

function Checkpoints.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return Checkpoints
