--!strict
-- Combat (client): binds MouseButton1 / KeyCode.F to fire Combat/Swing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Hitbox = require(ReplicatedStorage.Framework.Capability.Combat.Hitbox)

local Combat = { Id = "Combat" }
local DEFINITION = { Folder = "Combat", Events = { "Swing", "Hit" }, Functions = {} }

function Combat.Init(ctx: any): any
    local config = Hitbox.resolve(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local swingEvent = remotes.Swing :: RemoteEvent
    local hitEvent = remotes.Hit :: RemoteEvent

    local lastSwingAt: number? = nil
    local connections: { RBXScriptConnection } = {}

    local function trySwing()
        local now = os.clock()
        if not Hitbox.canSwing(lastSwingAt, now, config.Cooldown) then
            return
        end
        lastSwingAt = now
        swingEvent:FireServer()
    end

    table.insert(
        connections,
        UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
            if gameProcessed then
                return
            end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.F then
                trySwing()
            end
        end)
    )

    return {
        swing = trySwing,
        hitEvent = hitEvent,
        connections = connections,
    }
end

function Combat.Destroy(_ctx: any, api: any)
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return Combat
