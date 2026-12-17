--!strict
-- Feedback (client): builds the HUD panel, HP bar, wave banner, and toast stack from the game's
-- config and exposes notify/setStat/announce. It only reflects state; it never decides it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Panel = require(ReplicatedStorage.Framework.Capability.Feedback.Panel)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Toasts = require(ReplicatedStorage.Framework.Capability.Feedback.Toasts)
local Api = require(script.Api)
local Health = require(script.Health)
local Hud = require(script.Hud)
local Refresh = require(script.Refresh)
local Settings = require(script.Settings)
local Store = require(script.Store)
local Teardown = require(script.Teardown)
local Types = require(script.Types)

local Feedback = { Id = "Feedback" }

function Feedback.Init(ctx: any): any
    Teardown()

    local theme = Theme.normalise(ctx.Config)
    local settings = Settings.from(ctx.Config)
    local spec = Panel.normalise({ Title = settings.Title, Rows = settings.Rows })
    local parts = Hud(spec, theme)

    local suffixes: { [string]: string } = {}
    for _, row in ipairs(spec.Rows) do
        suffixes[row.Id] = row.Label
    end

    local current: Types.State = {
        gui = parts.gui,
        theme = theme,
        queue = Toasts.new({
            capacity = settings.Toasts.Capacity,
            ttl = settings.Toasts.Ttl,
        }),
        stack = parts.stack,
        labels = parts.labels,
        suffixes = suffixes,
        rendered = {},
        hpFill = parts.hpFill,
        hpText = parts.hpText,
        hpTween = nil,
        bannerFrame = parts.bannerFrame,
        bannerTitle = parts.bannerTitle,
        bannerSubtitle = parts.bannerSubtitle,
        bannerGen = 0,
        connections = {},
        charConnections = {},
        running = true,
    }
    Store.set(current)

    local player = Players.LocalPlayer
    if player.Character then
        Health.bindCharacter(current, player.Character)
    end
    table.insert(
        current.connections,
        player.CharacterAdded:Connect(function(character: Model)
            Health.bindCharacter(current, character)
        end)
    )

    return Api(current)
end

function Feedback.Start(_ctx: any, _api: any)
    local current = Store.get()
    if not current then
        return
    end
    task.spawn(Refresh, current)
end

function Feedback.Destroy()
    Teardown()
end

return Feedback
