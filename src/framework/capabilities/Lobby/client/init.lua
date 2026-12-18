--!strict
-- Lobby (client): renders a compact themed Lobby status banner when waiting or counting down.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local BannerView = require(script.BannerView)

local Lobby = { Id = "Lobby" }
local DEFINITION = { Folder = "Lobby", Events = { "State", "Ready" }, Functions = {} }

function Lobby.Init(ctx: any): any
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent
    local readyEvent = remotes.Ready :: RemoteEvent

    local theme = Theme.normalise(ctx.Config)
    local gui, banner, statusLabel, readyBtn = BannerView.build(theme)
    local isReady = false
    local connections: { RBXScriptConnection } = {}

    table.insert(
        connections,
        readyBtn.Activated:Connect(function()
            readyEvent:FireServer(not isReady)
        end)
    )

    table.insert(
        connections,
        stateEvent.OnClientEvent:Connect(function(state: any)
            if type(state) ~= "table" then
                return
            end
            local phase = state.phase
            if phase == "InMatch" then
                banner.Visible = false
                return
            end
            banner.Visible = true
            isReady = state.ready == true

            local playerCount = if type(state.playerCount) == "number" then state.playerCount else 0
            local readyCount = if type(state.readyCount) == "number" then state.readyCount else 0
            local minPlayers = if type(state.minPlayers) == "number" then state.minPlayers else 2

            if phase == "Countdown" then
                local countdown = if type(state.countdown) == "number" then state.countdown else 0
                statusLabel.Text = `MATCH STARTING IN {countdown}s ({readyCount}/{playerCount})`
            else
                statusLabel.Text = `LOBBY  {readyCount}/{playerCount} READY (MIN {minPlayers})`
            end

            if isReady then
                readyBtn.Text = "UNREADY"
                readyBtn.BackgroundColor3 = BannerView.colour(theme.Accent)
                readyBtn.TextColor3 = BannerView.colour(theme.Background)
            else
                readyBtn.Text = "READY"
                readyBtn.BackgroundColor3 = BannerView.colour(theme.Surface)
                readyBtn.TextColor3 = BannerView.colour(theme.Accent)
            end
        end)
    )

    return {
        gui = gui,
        connections = connections,
    }
end

function Lobby.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.gui then
        api.gui:Destroy()
    end
end

return Lobby
