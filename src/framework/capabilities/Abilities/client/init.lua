--!strict
-- Abilities (client): themed bottom-left compact skill bar (Shift/Q/E + touch buttons + cooldown overlay).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Controller = require(script.Controller)
local SkillBar = require(script.SkillBar)
local Types = require(script.Types)

local Abilities = { Id = "Abilities" }
local DEFINITION = { Folder = "Abilities", Events = { "Cast", "State" }, Functions = {} }

function Abilities.Init(ctx: any): Types.Api
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local castEvent = remotes.Cast :: RemoteEvent
    local stateEvent = remotes.State :: RemoteEvent

    local gui, slots = SkillBar.build(theme)
    local api: Types.Api = {
        gui = gui,
        slots = slots,
        tracker = Cooldown.new(),
        connections = {},
        running = true,
    }

    Controller.bind(api, castEvent, stateEvent)
    return api
end

function Abilities.Destroy(_ctx: any, api: Types.Api)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
    if api.gui then
        api.gui:Destroy()
        api.gui = nil
    end
end

return Abilities
