--!strict
-- Spawns chunky 3D Brainrot creature models on a player's personal plot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local CreatureDetails = require(script.Parent.CreatureDetails)
local PlotBuilder = require(script.Parent.PlotBuilder)

local CreatureSpawn = {}
local MESH_NAMES = { "BrainrotCat", "BrainrotDino", "BrainrotAlien" }
local RARITY_COLORS: { [string]: Color3 } = {
    Common = Color3.fromRGB(130, 232, 168),
    Rare = Color3.fromRGB(82, 212, 255),
    Epic = Color3.fromRGB(196, 118, 255),
    Mythic = Color3.fromRGB(255, 206, 62),
    Secret = Color3.fromRGB(255, 76, 178),
}

local function pickMesh(id: string): Model?
    local gm = ReplicatedStorage:FindFirstChild("GameMeshes")
    if not gm then
        return nil
    end
    local sum = 0
    for i = 1, #id do
        sum += string.byte(id, i)
    end
    local m = gm:FindFirstChild(MESH_NAMES[(sum % #MESH_NAMES) + 1])
    return if m and m:IsA("Model") then m else nil
end

local function addTag(anchor: BasePart, b: Brainrots.Brainrot, mut: Mutations.Mutation)
    local bb = Instance.new("BillboardGui")
    bb.Size, bb.StudsOffset, bb.MaxDistance, bb.Parent = UDim2.fromOffset(140, 42), Vector3.new(0, 3.0, 0), 42, anchor
    local t1 = Instance.new("TextLabel")
    t1.Size, t1.BackgroundTransparency, t1.TextStrokeTransparency = UDim2.fromScale(1, 0.56), 1, 0.25
    t1.TextColor3, t1.Font, t1.TextScaled, t1.Text =
        Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3]), Enum.Font.GothamBlack, true, b.name
    t1.Parent = bb
    local t2 = Instance.new("TextLabel")
    t2.Position, t2.Size, t2.BackgroundTransparency = UDim2.fromScale(0, 0.54), UDim2.fromScale(1, 0.46), 1
    t2.TextStrokeTransparency, t2.Font, t2.TextScaled = 0.25, Enum.Font.GothamBold, true
    t2.TextColor3 = RARITY_COLORS[b.rarity] or Color3.new(1, 1, 1)
    t2.Text, t2.Parent = string.format("%s • +$%d/s", b.rarity, math.floor(b.baseCps * mut.mult + 0.5)), bb
end

function CreatureSpawn.place(player: Player, b: Brainrots.Brainrot, mut: Mutations.Mutation, count: number)
    local plot = PlotBuilder.assign(player)
    if not plot or count > 12 then
        return
    end
    local pets = plot.folder:FindFirstChild("Pets") or Instance.new("Folder")
    pets.Name, pets.Parent = "Pets", plot.folder
    local pos = plot.laneStart + Vector3.new(((count - 1) % 4) * 5.2, 0.4, math.floor((count - 1) / 4) * 5.2)
    local col = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
    local tpl = pickMesh(b.id)
    local model = if tpl then tpl:Clone() else Instance.new("Model")
    model.Name, model.ModelStreamingMode = "Brainrot_" .. b.id, Enum.ModelStreamingMode.Atomic
    local body: BasePart
    if tpl then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
                d.Color = d.Color:Lerp(col, 0.35)
            end
        end
        body = assert(model:FindFirstChildWhichIsA("BasePart", true))
        model.PrimaryPart = body
        model:PivotTo(CFrame.new(pos))
    else
        local p = Instance.new("Part")
        p.Shape, p.Size, p.Position, p.Color, p.Anchored, p.CanCollide, p.Parent =
            Enum.PartType.Ball, Vector3.new(2.4, 2.4, 2.4), pos, col, true, false, model
        body, model.PrimaryPart = p, p
        CreatureDetails(p, b, mut)
    end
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
        return (a.cps or a.baseCps or 0) > (b.cps or b.baseCps or 0)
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
