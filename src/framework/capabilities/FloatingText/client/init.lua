--!strict
-- FloatingText (client): listens for FloatingText/Spawn and renders 3D world-space popups.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spec = require(ReplicatedStorage.Framework.Capability.FloatingText.Spec)
local PopupView = require(script.PopupView)

local FloatingText = { Id = "FloatingText" }
local DEFINITION = { Folder = "FloatingText", Events = { "Spawn" }, Functions = { "Ping" } }

function FloatingText.Init(ctx: any): any
    local config = Spec.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local spawnEvent = remotes.Spawn :: RemoteEvent
    local view = PopupView.new(config)
    local running = true

    local function show(position: any, kind: string, value: any, customText: string?)
        if not running then
            return
        end
        local payload = Spec.buildPayload(position, kind, value, customText)
        local pos = Vector3.new(payload.position[1], payload.position[2], payload.position[3])
        local style = Spec.styleOf(config, payload.kind)
        view.spawn(pos, payload.text, style)
    end

    local conn = spawnEvent.OnClientEvent:Connect(function(payload: any)
        if not running or type(payload) ~= "table" or type(payload.position) ~= "table" then
            return
        end
        local p = payload.position
        local pos = Vector3.new(tonumber(p[1]) or 0, tonumber(p[2]) or 0, tonumber(p[3]) or 0)
        local kind = if type(payload.kind) == "string" then payload.kind else "normal"
        local text = if type(payload.text) == "string" then payload.text else ""
        view.spawn(pos, text, Spec.styleOf(config, kind))
    end)

    return {
        show = show,
        destroy = function()
            running = false
            conn:Disconnect()
            view.destroy()
        end,
    }
end

function FloatingText.Destroy(_ctx: any, api: any)
    if api and type(api.destroy) == "function" then
        api.destroy()
    end
end

return FloatingText
