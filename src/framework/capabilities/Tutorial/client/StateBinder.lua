--!strict
-- Binds Tutorial server state updates and dismiss button events to the pill UI.

local PillView = require(script.Parent.PillView)

local StateBinder = {}

function StateBinder.bind(
    uiState: PillView.UiState,
    stateEvent: RemoteEvent,
    dismissEvent: RemoteEvent,
    onCleanup: () -> ()
)
    local dismissConn = uiState.dismissBtn.Activated:Connect(function()
        dismissEvent:FireServer()
        onCleanup()
    end)
    table.insert(uiState.connections, dismissConn)

    local stateConn = stateEvent.OnClientEvent:Connect(function(payload: any)
        if uiState.cleaned or type(payload) ~= "table" then
            return
        end
        if payload.Completed == true or payload.Dismissed == true then
            onCleanup()
            return
        end
        local index = tonumber(payload.StepIndex) or 1
        local total = tonumber(payload.Total) or 1
        local title = if type(payload.Title) == "string" then payload.Title else "Objective"
        local desc = if type(payload.Description) == "string" then payload.Description else ""
        uiState.header.Text = `STEP {index}/{total} · {title}`
        uiState.description.Text = desc
        uiState.pill.Visible = true
    end)
    table.insert(uiState.connections, stateConn)
end

return StateBinder
