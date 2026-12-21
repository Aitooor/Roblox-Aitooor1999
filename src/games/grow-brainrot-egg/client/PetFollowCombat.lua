--!strict
-- Spawns up to 12 Brainrot pets floating behind the player that dart toward hit meteors.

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
local started = false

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

function PetFollowCombat.start(remotes: { [string]: RemoteEvent })
    if started then
        return
    end
    started = true
    local f = Instance.new("Folder")
    f.Name, f.Parent, host = "LocalFollowPets", Workspace, f
    remotes.StateSync.OnClientEvent:Connect(function(state: any)
        if type(state) == "table" and type(state.creatures) == "table" and #state.creatures ~= #pets then
            rebuildPets(state.creatures)
        end
    end)
    remotes.HitVfx.OnClientEvent:Connect(function(pos: any)
        if typeof(pos) == "Vector3" and #pets > 0 then
            local now = os.clock()
            for i = 1, math.min(3, #pets) do
                local idx = ((math.floor(now * 5) + i - 1) % #pets) + 1
                pets[idx].attackPos = pos + Vector3.new((i - 2) * 1.4, 0.8, 0)
                pets[idx].attackUntil = now + 0.38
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
                targetCf = CFrame.lookAt(p.attackPos, root.Position)
            else
                local row, col = math.floor((p.slot - 1) / 4), (p.slot - 1) % 4
                local bob = math.sin(now * 3.2 + p.slot) * 0.45
                targetCf = root.CFrame * CFrame.new((col - 1.5) * 2.5, 1.4 + bob, 4.5 + row * 2.6)
            end
            p.model:PivotTo(p.model:GetPivot():Lerp(targetCf, 0.16))
        end
    end)
end

return PetFollowCombat
