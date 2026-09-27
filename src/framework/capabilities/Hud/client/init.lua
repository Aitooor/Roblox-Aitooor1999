--!strict
-- Hud (client): hands the pushed stats to Feedback's panel. It decides nothing; it
-- draws what the server says.

local Hud = { Id = "Hud" }
local DEFINITION = { Folder = "Hud", Events = { "Stats" }, Functions = {} }

function Hud.Init(ctx: any): any
    local feedback = ctx.get("Feedback")
    local remotes = ctx.Remotes.client(DEFINITION)
    local event = remotes.Stats :: RemoteEvent

    local function apply(values: { [string]: number })
        for id, value in pairs(values) do
            feedback.setStat(id, value)
        end
    end

    -- One connection, made when the capability initialises.
    event.OnClientEvent:Connect(apply)

    return { apply = apply }
end

return Hud
