--!strict
-- Zones (client): opens unlocked zone gates locally for the player who unlocked them.

local Workspace = game:GetService("Workspace")

local Zones = { Id = "Zones" }
local DEFINITION = { Folder = "Zones", Events = { "State", "Unlocked" }, Functions = {} }

local function openGate(gateId: string)
    local folder = Workspace:FindFirstChild("Zones")
    if not folder then
        return
    end
    local part = folder:FindFirstChild(`Gate_{gateId}`)
    if not part or not part:IsA("BasePart") then
        return
    end
    part.CanCollide = false
    part.Transparency = 0.85
    local gui = part:FindFirstChild("PriceTag")
    local label = if gui then gui:FindFirstChild("Label") else nil
    if label and label:IsA("TextLabel") then
        label.Text = "UNLOCKED"
        label.TextColor3 = Color3.fromRGB(120, 255, 160)
    end
end

function Zones.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local unlockedEvent = remotes.Unlocked :: RemoteEvent

    stateEvent.OnClientEvent:Connect(function(ids: any)
        if type(ids) ~= "table" then
            return
        end
        for _, gateId in ipairs(ids) do
            if type(gateId) == "string" then
                openGate(gateId)
            end
        end
    end)

    unlockedEvent.OnClientEvent:Connect(function(gateId: any)
        if type(gateId) == "string" then
            openGate(gateId)
        end
    end)

    return {}
end

return Zones
