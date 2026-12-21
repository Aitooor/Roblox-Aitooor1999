--!strict
-- Boss arena drama: glowing floor warning ring, pulsing PointLight, orbiting shards.

local RunService = game:GetService("RunService")

local BossArenaVfx = {}
local rgb = Color3.fromRGB

function BossArenaVfx.attach(bossPart: BasePart, center: Vector3): () -> ()
    local folder = Instance.new("Folder")
    folder.Name = "BossArenaVfx"
    folder.Parent = bossPart

    local light = Instance.new("PointLight")
    light.Color = rgb(255, 68, 168)
    light.Brightness = 3.2
    light.Range = 36
    light.Parent = bossPart

    local ringCount = 8
    for i = 1, ringCount do
        local ang = (i / ringCount) * math.pi * 2
        local seg = Instance.new("Part")
        seg.Name = "WarnSeg" .. tostring(i)
        seg.Anchored, seg.CanCollide, seg.CanTouch, seg.CanQuery = true, false, false, false
        seg.Size = Vector3.new(7.4, 0.35, 1.2)
        seg.Material = Enum.Material.Neon
        seg.Color = if i % 2 == 0 then rgb(255, 56, 128) else rgb(255, 174, 56)
        local pos = center + Vector3.new(math.cos(ang) * 13.5, -2.85, math.sin(ang) * 13.5)
        seg.CFrame = CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
        seg.Parent = folder
    end

    local shards: { Part } = {}
    for i = 1, 6 do
        local shard = Instance.new("Part")
        shard.Name = "OrbitShard" .. tostring(i)
        shard.Anchored, shard.CanCollide, shard.CanTouch, shard.CanQuery = true, false, false, false
        shard.Size = Vector3.new(1.5, 4.4, 1.5)
        shard.Material = Enum.Material.Neon
        shard.Color = if i % 2 == 0 then rgb(188, 92, 255) else rgb(255, 76, 178)
        shard.Parent = folder
        table.insert(shards, shard)
    end

    local t = 0
    local conn: RBXScriptConnection? = nil
    local function cleanup()
        if conn then
            conn:Disconnect()
            conn = nil
        end
        if folder.Parent then
            folder:Destroy()
        end
    end

    conn = RunService.Heartbeat:Connect(function(dt: number)
        if not bossPart.Parent then
            cleanup()
            return
        end
        t += dt
        local pulse = 0.5 + 0.5 * math.sin(t * 4.5)
        light.Brightness = 2.4 + pulse * 2.2
        light.Range = 28 + pulse * 18
        local bossPos = bossPart.Position
        for i, shard in ipairs(shards) do
            local ang = t * 1.45 + (i / #shards) * math.pi * 2
            local yOff = math.sin(t * 2.5 + i) * 2.2
            local pos = bossPos + Vector3.new(math.cos(ang) * 11, yOff, math.sin(ang) * 11)
            shard.CFrame = CFrame.new(pos) * CFrame.Angles(t + i, ang, 0.45)
        end
    end)

    return cleanup
end

return BossArenaVfx
