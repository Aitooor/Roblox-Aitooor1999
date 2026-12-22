--!strict
local prompt = require(script.Parent.RoutePrompt)
local Island = {}

function Island.build(parent: Instance, center: Vector3)
    local function slab(name: string, size: Vector3, pos: Vector3, color: Color3, solid: boolean)
        local p = Instance.new("Part")
        p.Name, p.Size, p.Position, p.Color = name, size, pos, color
        p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, solid, false, solid
        p.Material, p.Parent = Enum.Material.SmoothPlastic, parent
        return p
    end
    slab("Foundation", Vector3.new(32, 7, 32), center - Vector3.new(0, 4.3, 0), Color3.fromRGB(66, 39, 130), true)
    slab("Floor", Vector3.new(30, 1, 30), center - Vector3.new(0, 0.4, 0), Color3.fromRGB(133, 88, 231), true)
    for _, side in { -1, 1 } do
        for i = -1, 1 do
            local p = slab(
                "StarPillar",
                Vector3.new(2, 8 + math.abs(i) * 2, 2),
                center + Vector3.new(side * 13, 4, i * 10),
                Color3.fromRGB(191, 99, 255),
                false
            )
            p.Orientation = Vector3.new(0, 45, side * 8)
        end
    end
    prompt.pad(parent, center, Color3.fromRGB(255, 201, 68), "GalaxyReturn")
end

return Island
