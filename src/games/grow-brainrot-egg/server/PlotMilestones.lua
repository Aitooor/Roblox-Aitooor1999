--!strict
-- Collection trophies displayed beside the personal nest.
local Milestones = {}
local views: { [Player]: { model: Model, tier: number, gems: { BasePart }, label: TextLabel } } = {}
local thresholds = { 5, 15, 30 }
local colors = { Color3.fromRGB(89, 222, 255), Color3.fromRGB(255, 195, 72), Color3.fromRGB(199, 110, 255) }

function Milestones.mount(player: Player, folder: Folder, nest: Vector3)
    if views[player] then
        return
    end
    local model = Instance.new("Model")
    model.Name = "CollectionTrophies"
    local gems: { BasePart } = {}
    for i = 1, 3 do
        local pos = nest + Vector3.new((i - 2) * 2.8, 0, -6)
        local base = Instance.new("Part")
        base.Name, base.Size = "Pedestal", Vector3.new(2.2, 0.6, 2.2)
        base.Position, base.Color = pos, Color3.fromRGB(50, 39, 82)
        base.Anchored, base.CanCollide, base.Parent = true, false, model
        local gem = Instance.new("Part")
        gem.Name, gem.Size = "Trophy", Vector3.new(1.25, 2, 1.25)
        gem.CFrame = CFrame.new(pos + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.pi / 4)
        gem.Shape, gem.Anchored, gem.CanCollide = Enum.PartType.Ball, true, false
        gem.Parent = model
        table.insert(gems, gem)
    end
    local bb = Instance.new("BillboardGui")
    bb.Size, bb.StudsOffset, bb.MaxDistance = UDim2.fromOffset(168, 30), Vector3.new(0, 3.2, 0), 22
    bb.Adornee, bb.Parent = gems[2], model
    local label = Instance.new("TextLabel")
    label.Size, label.BackgroundColor3, label.TextColor3 =
        UDim2.fromScale(1, 1), Color3.fromRGB(30, 22, 56), Color3.new(1, 1, 1)
    label.Font, label.TextSize, label.Parent = Enum.Font.GothamBold, 14, bb
    Instance.new("UICorner", label).CornerRadius = UDim.new(0, 8)
    model.Parent = folder
    views[player] = { model = model, tier = -1, gems = gems, label = label }
end

function Milestones.update(player: Player, collection: { [string]: boolean })
    local view = views[player]
    if not view then
        return
    end
    local count, tier = 0, 0
    for _, owned in pairs(collection) do
        if owned then
            count += 1
        end
    end
    for i, goal in thresholds do
        if count >= goal then
            tier = i
        end
    end
    if view.tier == tier and view.label:GetAttribute("Count") == count then
        return
    end
    view.tier = tier
    view.label:SetAttribute("Count", count)
    for i, gem in view.gems do
        gem.Color = if i <= tier then colors[i] else Color3.fromRGB(75, 70, 90)
        gem.Material = if i <= tier then Enum.Material.Neon else Enum.Material.Slate
        gem.Transparency = if i <= tier then 0 else 0.45
    end
    view.label.Text = if tier < 3
        then string.format("Colección %d/%d", count, thresholds[tier + 1])
        else string.format("Colección %d ★", count)
end

function Milestones.remove(player: Player)
    if views[player] then
        views[player].model:Destroy()
        views[player] = nil
    end
end

return Milestones
