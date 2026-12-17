--!strict
-- Minigames (client): renders the PARTY tab in Ui and announces new rounds via Feedback.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rotation = require(ReplicatedStorage.Framework.Capability.Minigames.Rotation)

local Minigames = { Id = "Minigames" }
local DEFINITION = { Folder = "Minigames", Events = { "State" }, Functions = {} }

function Minigames.Init(ctx: any): any
    local ui = ctx.get("Ui")
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent

    local currentMode: Rotation.ModeSpec? = nil
    local remaining = 0
    local lastAnnouncedKey: string? = nil

    local api: any = {
        feedback = nil :: any,
        connections = {} :: { RBXScriptConnection },
    }

    local function render()
        local title, subtitle = Rotation.formatBanner(currentMode, remaining)
        local reward = if currentMode then `{currentMode.Reward} Coins` else "-"
        local rows = {
            { Id = "party_mode", Label = "Active Mode", Value = title, Action = "none", Enabled = false },
            { Id = "party_info", Label = "Status", Value = subtitle, Action = "none", Enabled = false },
            { Id = "party_reward", Label = "Round Bonus", Value = reward, Action = "none", Enabled = false },
        }
        ui.render("party", "PARTY", rows, function() end)
    end

    render()

    table.insert(
        api.connections,
        stateEvent.OnClientEvent:Connect(function(payload: any)
            if type(payload) ~= "table" or type(payload.mode) ~= "table" then
                return
            end
            currentMode = payload.mode :: Rotation.ModeSpec
            remaining = if type(payload.remaining) == "number" then payload.remaining else 0
            render()

            local roundKey = `{payload.mode.Id}_{tostring(payload.index)}`
            if roundKey ~= lastAnnouncedKey and api.feedback and type(api.feedback.announce) == "function" then
                lastAnnouncedKey = roundKey
                local title, subtitle = Rotation.formatBanner(currentMode, remaining)
                api.feedback.announce(title, subtitle)
            end
        end)
    )

    return api
end

function Minigames.Start(ctx: any, api: any)
    api.feedback = ctx.get("Feedback")
end

function Minigames.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    api.feedback = nil
end

return Minigames
