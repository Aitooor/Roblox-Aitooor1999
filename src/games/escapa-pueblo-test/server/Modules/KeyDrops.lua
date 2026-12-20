--!strict
-- One recoverable bundle per carrier. Only the round server may collect it.
local Drops = {}

function Drops.place(parent: Instance, grid: { Vector3 }, pos: Vector3, count: number, skip: any): any
    local at, best = grid[23], math.huge
    for id, node in grid do
        local distance = (node - pos).Magnitude
        if id <= 50 and not skip[id] and distance < best then
            at, best = node, distance
        end
    end
    local model = Instance.new("Model")
    model.Name = "LostKeys"
    local function piece(offset: Vector3, size: Vector3)
        local part = Instance.new("Part")
        part.Size = size
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.Position = at + offset
        part.Color = Color3.fromRGB(255, 199, 42)
        part.Material = Enum.Material.Neon
        part.Parent = model
    end
    piece(Vector3.new(0, 2.4, 0), Vector3.new(0.22, 1.8, 0.24))
    for _, y in { 1.6, 2.05 } do
        piece(Vector3.new(0.3, y, 0), Vector3.new(0.65, 0.18, 0.25))
    end
    for i = 1, 12 do
        local a = i * math.pi / 6
        piece(Vector3.new(0.48 * math.cos(a), 3.7 + 0.48 * math.sin(a), 0), Vector3.one * 0.27)
    end
    local marker = Instance.new("BillboardGui")
    marker.Size = UDim2.fromOffset(108, 42)
    marker.StudsOffsetWorldSpace = Vector3.yAxis * 3
    marker.AlwaysOnTop = true
    marker.Parent = model:FindFirstChildOfClass("Part")
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = "🔑 ×" .. count .. " ↓"
    label.TextScaled = true
    label.TextColor3 = Color3.fromRGB(255, 223, 89)
    label.TextStrokeTransparency = 0.15
    label.Parent = marker
    model.Parent = parent
    return { pos = at, model = model, count = count }
end

return Drops
