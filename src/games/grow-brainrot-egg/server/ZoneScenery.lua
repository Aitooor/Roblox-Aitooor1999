--!strict
-- Decorative landmarks sit outside the central walking lanes.
local Scenery = {}
local rgb, v = Color3.fromRGB, Vector3.new

local function part(parent: Instance, size: Vector3, pose: CFrame, color: Color3, glow: boolean): Part
    local p = Instance.new("Part")
    p.Size, p.CFrame, p.Color = size, pose, color
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
    p.Material, p.Parent = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic, parent
    return p
end

local function floating(parent: Instance, position: Vector3, color: Color3, index: number)
    local shard = part(parent, v(1.7, 3.2, 1.7), CFrame.new(position) * CFrame.Angles(0, 0.7, 0.4), color, true)
    shard.Name = "FloatingShard"
    shard:SetAttribute("Phase", index * 1.7)
    shard:AddTag("BrainrotZoneFloat")
end

function Scenery.build(parent: Instance, center: Vector3, kind: string)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "Landmarks_" .. kind, parent
    local accent = if kind == "crystal"
        then rgb(74, 236, 255)
        elseif kind == "volcano" then rgb(255, 91, 56)
        else rgb(209, 113, 255)
    for _, side in { -1, 1 } do
        local base = CFrame.new(center + v(side * 13, 0, 0))
        if kind == "volcano" then
            for i = -1, 1 do
                local pose = base * CFrame.new(0, 3, i * 7) * CFrame.Angles(0, 0, side * 0.22)
                part(folder, v(2.4, 6 + (i + 1) * 1.2, 3), pose, rgb(55, 39, 93), false)
                part(folder, v(0.35, 5, 3.1), pose, accent, true)
            end
        else
            for i = -1, 1 do
                local pos = base.Position + v(0, 3 + math.abs(i), i * 7)
                floating(folder, pos, accent, i + side * 3)
                part(folder, v(2.8, 0.35, 2.8), CFrame.new(pos - v(0, 3, 0)), rgb(255, 202, 72), true)
            end
        end
    end
end

return Scenery
