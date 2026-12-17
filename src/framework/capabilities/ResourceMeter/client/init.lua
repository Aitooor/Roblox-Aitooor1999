--!strict
-- ResourceMeter (client): subscribes to server meter state and drives MeterStack.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeterStack = require(script.MeterStack)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local Vitals = require(ReplicatedStorage.Framework.Capability.ResourceMeter.Vitals)

local ResourceMeter = { Id = "ResourceMeter" }
local DEFINITION = { Folder = "ResourceMeter", Events = { "State" }, Functions = { "Refill" } }

function ResourceMeter.Init(ctx: any): any
    local meters = Vitals.resolve(ctx.Config)
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent

    local gui, update = MeterStack.build(meters, theme)
    local conn = stateEvent.OnClientEvent:Connect(update)

    return {
        gui = gui,
        connection = conn,
    }
end

function ResourceMeter.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
    if api.gui then
        api.gui:Destroy()
        api.gui = nil
    end
end

return ResourceMeter
