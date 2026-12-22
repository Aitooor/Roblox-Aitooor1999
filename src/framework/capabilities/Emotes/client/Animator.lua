--!strict
-- Apply procedural R15 emote poses after the Animator updates the joints.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Keyframes = require(ReplicatedStorage.Framework.Capability.Emotes.Keyframes)
local RigJoints = require(script.Parent.RigJoints)
local Vfx = require(script.Parent.Vfx)

local Animator = {}

type Session = {
    character: Model,
    humanoid: Humanoid?,
    joints: { [string]: RigJoints.Joint },
    emoteId: string,
    startedAt: number,
    duration: number,
    loop: boolean,
    cleanupVfx: () -> (),
}

function Animator.new(onAutoStop: () -> ())
    local sessions: { [Player]: Session } = {}

    local function stop(player: Player)
        local session = sessions[player]
        if session then
            sessions[player] = nil
            RigJoints.reset(session.joints)
            session.cleanupVfx()
        end
    end

    local function play(player: Player, emoteId: string, duration: number, loop: boolean, accent: { number })
        stop(player)
        local character = player.Character
        if not character then
            return
        end
        sessions[player] = {
            character = character,
            humanoid = character:FindFirstChildOfClass("Humanoid"),
            joints = RigJoints.collect(character),
            emoteId = emoteId,
            startedAt = os.clock(),
            duration = duration,
            loop = loop,
            cleanupVfx = Vfx.attach(character, accent),
        }
    end

    local stepped = RunService.PreSimulation:Connect(function()
        local now = os.clock()
        for player, s in pairs(sessions) do
            local elapsed = now - s.startedAt
            local expired = not s.loop and s.duration > 0 and elapsed >= s.duration
            local hum = s.humanoid
            local moved = player == Players.LocalPlayer
                and hum ~= nil
                and (hum.MoveDirection.Magnitude > 0.15 or hum:GetState() == Enum.HumanoidStateType.Freefall)
            if not s.character.Parent or expired or moved then
                stop(player)
                if player == Players.LocalPlayer and (expired or moved) then
                    onAutoStop()
                end
                continue
            end
            RigJoints.apply(s.joints, Keyframes.evaluate(s.emoteId, elapsed), math.min(1, elapsed / 0.18))
        end
    end)

    return {
        play = play,
        stop = stop,
        destroy = function()
            stepped:Disconnect()
            for player in pairs(sessions) do
                stop(player)
            end
        end,
    }
end

return Animator
