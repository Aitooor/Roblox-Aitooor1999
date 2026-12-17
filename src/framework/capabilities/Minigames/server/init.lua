--!strict
-- Minigames (server): rotates active minigame modes in Start, awards round bonuses,
-- and replicates State to clients.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rotation = require(ReplicatedStorage.Framework.Capability.Minigames.Rotation)

local Minigames = { Id = "Minigames" }
local DEFINITION = { Folder = "Minigames", Events = { "State" }, Functions = {} }

function Minigames.Init(ctx: any): any
    return {
        economy = ctx.get("Economy"),
        progress = ctx.get("Progress"),
        stateEvent = ctx.Remotes.server(DEFINITION).State :: RemoteEvent,
        modes = Rotation.resolve(ctx.Config),
        modeIndex = 1,
        remaining = 0,
        current = nil :: Rotation.ModeSpec?,
        running = false,
        connections = {} :: { RBXScriptConnection },
    }
end

local function makePayload(api: any): any
    return { mode = api.current, remaining = math.max(0, math.ceil(api.remaining)), index = api.modeIndex }
end

function Minigames.Start(_ctx: any, api: any)
    local initial = Rotation.pickMode(api.modes, api.modeIndex)
    if not initial then
        return
    end
    api.running = true
    api.current = initial
    api.remaining = initial.Duration

    table.insert(
        api.connections,
        Players.PlayerAdded:Connect(function(player: Player)
            if api.current then
                api.stateEvent:FireClient(player, makePayload(api))
            end
        end)
    )
    api.stateEvent:FireAllClients(makePayload(api))

    task.spawn(function()
        while api.running do
            local dt = task.wait(1)
            if not api.running then
                break
            end
            api.remaining -= dt
            if api.remaining <= 0 and api.current then
                for _, player in ipairs(Players:GetPlayers()) do
                    if api.current.Reward > 0 then
                        api.economy.add(player, api.current.Reward, `minigame_{api.current.Id}`)
                    end
                    api.progress.add(player, "Rounds", 1)
                end
                api.modeIndex += 1
                local nextMode = Rotation.pickMode(api.modes, api.modeIndex)
                if nextMode then
                    api.current = nextMode
                    api.remaining = nextMode.Duration
                    api.stateEvent:FireAllClients(makePayload(api))
                end
            end
        end
    end)
end

function Minigames.Destroy(_ctx: any, api: any)
    api.running = false
    for _, conn in ipairs(api.connections) do
        conn:Disconnect()
    end
    api.connections = {}
end

return Minigames
