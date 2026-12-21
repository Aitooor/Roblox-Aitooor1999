--!strict
-- Spawns procedural 3D Brainrot creature displays on a player's plot lane.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local PlotBuilder = require(script.Parent.PlotBuilder)

local CreatureSpawn = {}

function CreatureSpawn.place(player: Player, b: Brainrots.Brainrot, mut: Mutations.Mutation, count: number)
    local plot = PlotBuilder.assign(player)
    if not plot then
        return
    end
    if count > 12 then
        return
    end
    local pets = plot.folder:FindFirstChild("Pets") or Instance.new("Folder")
    pets.Name = "Pets"
    pets.Parent = plot.folder
    local idx = count
    local pos = plot.laneStart + Vector3.new(((idx - 1) % 4) * 5.2, 0, math.floor((idx - 1) / 4) * 5.2)
    local body = Instance.new("Part")
    body.Name = "Brainrot_" .. b.id
    body.Size = Vector3.new(2.4, 2.4, 2.4)
    body.Position = pos
    body.Anchored = true
    body.Color = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    body.Material = if mut.id == "normal" then Enum.Material.SmoothPlastic else Enum.Material.Neon
    local model = Instance.new("Model")
    model.Name = body.Name
    model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
    body.Parent = model
    model.PrimaryPart = body
    body.CanTouch = false
    body.Shape = Enum.PartType.Ball
    body.CanCollide = false
    body.CanQuery = false
    require(script.Parent.CreatureDetails)(body, b, mut)
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(120, 32)
    bb.StudsOffset = Vector3.new(0, 2.4, 0)
    bb.Parent = body
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    lbl.Font = Enum.Font.GothamBold
    lbl.TextScaled = true
    lbl.Text = b.name
    lbl.Parent = bb
    bb.MaxDistance = 70
    model:AddTag("EggPlotCreature")
    model.Parent = pets
end

function CreatureSpawn.refresh(player: Player, creatures: { any })
    local plot = PlotBuilder.assign(player)
    if not plot then
        return
    end
    local pets = plot.folder:FindFirstChild("Pets")
    if pets then
        pets:ClearAllChildren()
    end
    local best = table.clone(creatures)
    table.sort(best, function(a, b)
        return a.baseCps > b.baseCps
    end)
    for i = 1, math.min(12, #best) do
        local c = best[i]
        local b, m = Brainrots.byId(c.creatureId), Mutations.byId(c.mutationId)
        if b and m then
            CreatureSpawn.place(player, b, m, i)
        end
    end
end

return CreatureSpawn
