--!strict
-- Spawns procedural 3D Brainrot creature displays on a player's plot lane.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local CreatureDetails = require(script.Parent.CreatureDetails)
local PlotBuilder = require(script.Parent.PlotBuilder)

local CreatureSpawn = {}

local RARITY_COLORS: { [string]: Color3 } = {
    Common = Color3.fromRGB(130, 232, 168),
    Rare = Color3.fromRGB(82, 212, 255),
    Epic = Color3.fromRGB(196, 118, 255),
    Mythic = Color3.fromRGB(255, 206, 62),
    Secret = Color3.fromRGB(255, 76, 178),
}

local function mkLbl(parent: Instance, y: number, h: number, color: Color3, font: Enum.Font, text: string)
    local lbl = Instance.new("TextLabel")
    lbl.Position, lbl.Size = UDim2.fromScale(0, y), UDim2.fromScale(1, h)
    lbl.BackgroundTransparency, lbl.TextStrokeTransparency = 1, 0.25
    lbl.TextColor3, lbl.Font, lbl.TextScaled, lbl.Text = color, font, true, text
    lbl.Parent = parent
end

local function addTag(body: Part, b: Brainrots.Brainrot, mut: Mutations.Mutation)
    local bb = Instance.new("BillboardGui")
    bb.Size, bb.StudsOffset, bb.MaxDistance = UDim2.fromOffset(148, 46), Vector3.new(0, 2.85, 0), 72
    bb.Parent = body
    local mutCol = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    mkLbl(bb, 0, 0.56, mutCol, Enum.Font.GothamBlack, b.name)
    local cps = math.floor(b.baseCps * mut.mult + 0.5)
    local sub = string.format("%s • +$%d/s", b.rarity, cps)
    mkLbl(bb, 0.54, 0.46, RARITY_COLORS[b.rarity] or Color3.new(1, 1, 1), Enum.Font.GothamBold, sub)
end

function CreatureSpawn.place(player: Player, b: Brainrots.Brainrot, mut: Mutations.Mutation, count: number)
    local plot = PlotBuilder.assign(player)
    if not plot or count > 12 then
        return
    end
    local pets = plot.folder:FindFirstChild("Pets") or Instance.new("Folder")
    pets.Name, pets.Parent = "Pets", plot.folder
    local pos = plot.laneStart + Vector3.new(((count - 1) % 4) * 5.2, 0, math.floor((count - 1) / 4) * 5.2)
    local body = Instance.new("Part")
    body.Name, body.Shape, body.Size, body.Position =
        "Brainrot_" .. b.id, Enum.PartType.Ball, Vector3.new(2.4, 2.4, 2.4), pos
    body.Anchored, body.CanCollide, body.CanTouch, body.CanQuery = true, false, false, false
    body.Color = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    body.Material = if mut.id == "normal" then Enum.Material.SmoothPlastic else Enum.Material.Neon
    local model = Instance.new("Model")
    model.Name, model.ModelStreamingMode = body.Name, Enum.ModelStreamingMode.Atomic
    body.Parent = model
    model.PrimaryPart = body
    CreatureDetails(body, b, mut)
    addTag(body, b, mut)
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
