--!strict
-- BossBar (client): themed top-center Boss HP bar below the HUD when a Boss is active.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.BossBar.Spec)
local Theme = require(ReplicatedStorage.Framework.Capability.Ui.Theme)
local BarView = require(script.BarView)

local BossBar = { Id = "BossBar" }
local DEFINITION = { Folder = "BossBar", Events = { "State" }, Functions = {} }

local function applyState(handles: BarView.BarHandles, spec: Spec.Config, payload: any)
    if type(payload) ~= "table" or not payload.active then
        handles.container.Visible = false
        return
    end
    local hp = if type(payload.hp) == "number" then payload.hp else 0
    local maxHp = if type(payload.maxHp) == "number" then payload.maxHp else 0
    local name = if type(payload.name) == "string" and payload.name ~= "" then payload.name else spec.Title

    handles.titleLabel.Text = name
    handles.fill.Size = UDim2.fromScale(Spec.progress(hp, maxHp), 1)
    handles.hpLabel.Text = Spec.formatHp(hp, maxHp)
    handles.container.Visible = true
end

function BossBar.Init(ctx: any): any
    local spec = Spec.resolve(ctx.Config)
    local theme = Theme.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local stateEvent = remotes.State :: RemoteEvent

    local handles = BarView.build(spec, theme)

    local conn = stateEvent.OnClientEvent:Connect(function(payload: any)
        applyState(handles, spec, payload)
    end)

    return {
        gui = handles.gui,
        connection = conn,
    }
end

function BossBar.Destroy(_ctx: any, api: any)
    if api.connection then
        api.connection:Disconnect()
        api.connection = nil
    end
    if api.gui then
        api.gui:Destroy()
        api.gui = nil
    end
end

return BossBar
