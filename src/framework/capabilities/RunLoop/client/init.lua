--!strict
-- RunLoop (client): themed Run Summary / Play Again modal.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Summary = require(ReplicatedStorage.Framework.Capability.RunLoop.Summary)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local ModalView = require(script.ModalView)

local RunLoop = { Id = "RunLoop" }
local DEFINITION = { Folder = "RunLoop", Events = { "Ended", "Restart" }, Functions = {} }

function RunLoop.Init(ctx: any): any
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local endedEvent = remotes.Ended :: RemoteEvent
    local restartEvent = remotes.Restart :: RemoteEvent

    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    local view = ModalView.build(theme, playerGui)

    return {
        gui = view.gui,
        backdrop = view.backdrop,
        heading = view.heading,
        waveLabel = view.waveLabel,
        killsLabel = view.killsLabel,
        coinsLabel = view.coinsLabel,
        durationLabel = view.durationLabel,
        playAgainButton = view.playAgainButton,
        endedEvent = endedEvent,
        restartEvent = restartEvent,
    }
end

function RunLoop.Start(_ctx: any, api: any)
    api.endedEvent.OnClientEvent:Connect(function(payload: any)
        local formatted = Summary.format(payload)
        api.heading.Text = formatted.title
        api.waveLabel.Text = formatted.waveLine
        api.killsLabel.Text = formatted.killsLine
        api.coinsLabel.Text = formatted.coinsLine
        api.durationLabel.Text = formatted.durationLine
        api.backdrop.Visible = true
    end)

    api.playAgainButton.Activated:Connect(function()
        api.backdrop.Visible = false
        api.restartEvent:FireServer()
    end)
end

function RunLoop.Destroy(_ctx: any, api: any)
    api.gui:Destroy()
end

return RunLoop
