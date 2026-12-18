--!strict
-- Checkpoint progression, teleportation, and stage rewards for Obby.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Course = require(ReplicatedStorage.Framework.Capability.Obby.Course)
local Parts = require(script.Parent.Parts)

local Checkpoints = {}

function Checkpoints.highestFor(persistence: any, player: Player): number
    local stats = persistence.get(player).stats
    local saved = stats[Course.STAGE_COUNTER]
    if type(saved) == "number" and saved >= 1 then
        return saved
    end
    return 1
end

function Checkpoints.teleportTo(course: Course.CourseData, player: Player, index: number)
    local character = player.Character
    if not character then
        return
    end
    local pos = Course.checkpointPosition(course, index)
    character:PivotTo(CFrame.new(pos[1], pos[2], pos[3]))
end

function Checkpoints.build(
    course: Course.CourseData,
    folder: Folder,
    persistence: any,
    economy: any,
    checkpointReached: any
)
    for _, cp in ipairs(course.Checkpoints) do
        local part = Parts.makePart(`Checkpoint_{cp.Index}`, cp.Position, cp.Size, folder)
        part.Color = if cp.IsFinish then Color3.fromRGB(255, 205, 60) else Color3.fromRGB(75, 210, 255)
        part.Material = Enum.Material.Neon
        part.CanCollide = false
        Parts.buildCheckpointTag(cp, part)

        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player then
                return
            end
            local current = Checkpoints.highestFor(persistence, player)
            if Course.canAdvanceCheckpoint(current, cp.Index) then
                persistence.setCounter(player, Course.STAGE_COUNTER, cp.Index)
                if cp.Reward > 0 then
                    economy.add(player, cp.Reward, `obby_cp_{cp.Index}`)
                end
                if cp.IsFinish and not persistence.hasReward(player, "obby_finish") then
                    persistence.markReward(player, "obby_finish")
                end
                checkpointReached:fire(player, cp.Index, cp.IsFinish)
            end
        end)
    end
end

return Checkpoints
