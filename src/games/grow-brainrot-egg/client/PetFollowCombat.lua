--!strict
-- Spawns up to 12 forward-facing Brainrot pets that swarm and bounce-attack hit meteors.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local buildPetVisual = require(script.Parent.PetFollowMesh)

local PetFollowCombat = {}
local host: Folder? = nil
local pets: { { model: Model, slot: number, attackPos: Vector3?, attackUntil: number } } = {}
local lastSig = ""
local started = false

local function computeSignature(creatures: { any }): string
    local parts: { string } = {}
    for i = 1, math.min(12, #creatures) do
        local c = creatures[i]
        table.insert(parts, tostring(c.creatureId) .. ":" .. tostring(c.mutationId))
    end
    return table.concat(parts, "|")
end

local function rebuildPets(creatures: { any })
    if not host then
        return
    end
    host:ClearAllChildren()
    table.clear(pets)
    for i = 1, math.min(12, #creatures) do
        local c = creatures[i]
        local b = Brainrots.byId(c.creatureId) or Brainrots.list()[1]
        local m = Mutations.byId(c.mutationId) or Mutations.list()[1]
        local mdl = buildPetVisual(b, m)
        mdl.Parent = host
        table.insert(pets, { model = mdl, slot = i, attackPos = nil, attackUntil = 0 })
    end
end

function PetFollowCombat.sync(state: any)
    if type(state) ~= "table" or type(state.creatures) ~= "table" then
        return
    end
    local sig = computeSignature(state.creatures)
    if sig ~= lastSig then
        lastSig = sig
        rebuildPets(state.creatures)
    end
end

function PetFollowCombat.start(remotes: { [string]: RemoteEvent })
    if started then
        return
    end
    started = true
    local f = Instance.new("Folder")
    f.Name, f.Parent, host = "LocalFollowPets", Workspace, f
    remotes.StateSync.OnClientEvent:Connect(PetFollowCombat.sync)
    remotes.HitVfx.OnClientEvent:Connect(function(pos: any)
        if typeof(pos) == "Vector3" and #pets > 0 then
            local now, count = os.clock(), math.min(6, #pets)
            for i = 1, count do
                local ang = (i - 1) * (math.pi * 2 / math.max(1, count))
                pets[i].attackPos = pos + Vector3.new(math.cos(ang) * 3.4, 0.9, math.sin(ang) * 3.4)
                pets[i].attackUntil = now + 1.15
            end
        end
    end)
    RunService.RenderStepped:Connect(function()
        local char = Players.LocalPlayer.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
        if not root then
            return
        end
        local now = os.clock()
        for _, p in ipairs(pets) do
            local targetCf: CFrame
            if p.attackPos and now < p.attackUntil then
                local hop = math.abs(math.sin(now * 14 + p.slot)) * 1.4
                local at = p.attackPos + Vector3.new(0, hop, 0)
                targetCf = CFrame.lookAt(at, at + root.CFrame.LookVector) * CFrame.Angles(0, math.pi, 0)
            else
                -- Keep companions beside the player and ahead of the camera.
                local row, lane = math.floor((p.slot - 1) / 4), (p.slot - 1) % 4
                local side = if lane % 2 == 0 then -1 else 1
                local x = side * (5.2 + math.floor(lane / 2) * 2.8)
                local bob = math.sin(now * 3.8 + p.slot) * 0.42
                targetCf = root.CFrame * CFrame.new(x, 1.2 + bob, -1.5 - row * 3)
            end
            p.model:PivotTo(p.model:GetPivot():Lerp(targetCf, 0.2))
        end
    end)
end

return PetFollowCombat
