--!strict
-- Obby (server): builds deterministic 3D course in Workspace.Obby (platforms,
-- killbricks, jump pads, checkpoints), saves highest checkpoint in Persistence,
-- teleports on lava touch, and grants coins on new checkpoints/finish.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Course = require(ReplicatedStorage.Framework.Capability.Obby.Course)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)
local Checkpoints = require(script.Checkpoints)
local Obstacles = require(script.Obstacles)
local Parts = require(script.Parts)
local PlayerLifecycle = require(script.PlayerLifecycle)

local Obby = { Id = "Obby" }

function Obby.Init(ctx: any): any
    local persistence = ctx.get("Persistence")
    local economy = ctx.get("Economy")
    local course = Course.normalise(ctx.Config)
    local checkpointReached = Signal.new()

    local folder = Instance.new("Folder")
    folder.Name = "Obby"
    folder.Parent = Workspace

    local lavaDebounce: { [Player]: boolean } = {}
    local jumpDebounce: { [Player]: boolean } = {}

    local function highestCheckpointFor(player: Player): number
        return Checkpoints.highestFor(persistence, player)
    end

    local function teleportToCheckpoint(player: Player, index: number)
        Checkpoints.teleportTo(course, player, index)
    end

    Parts.buildPlatforms(course.Platforms, folder)
    Obstacles.buildKillbricks(course.Killbricks, folder, lavaDebounce, function(player: Player)
        teleportToCheckpoint(player, highestCheckpointFor(player))
    end)
    Obstacles.buildJumpPads(course.JumpPads, folder, jumpDebounce)
    Checkpoints.build(course, folder, persistence, economy, checkpointReached)

    PlayerLifecycle.bind(function(player: Player)
        teleportToCheckpoint(player, highestCheckpointFor(player))
    end, function(player: Player)
        lavaDebounce[player] = nil
        jumpDebounce[player] = nil
    end)

    return {
        course = course,
        checkpointReached = checkpointReached,
        highestCheckpointFor = highestCheckpointFor,
        teleportToCheckpoint = teleportToCheckpoint,
        folder = folder,
    }
end

function Obby.Destroy(_ctx: any, api: any)
    if api.folder then
        api.folder:Destroy()
    end
end

return Obby
