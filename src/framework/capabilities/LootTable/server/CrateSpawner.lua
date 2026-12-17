--!strict
-- Spawns glowing 3D loot crates in Workspace/LootDrops with touch claim, respawn, and cleanup.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local CrateSpawner = {}

export type Spawner = {
    destroyAll: () -> (),
}

function CrateSpawner.spawn(count: number, radius: number, respawnSeconds: number, onClaim: (Player) -> ()): Spawner
    local folder = Instance.new("Folder")
    folder.Name = "LootDrops"
    folder.Parent = Workspace

    local alive = true
    local connections: { RBXScriptConnection } = {}

    for i = 1, count do
        local angle = ((i - 1) / math.max(1, count)) * math.pi * 2
        local part = Instance.new("Part")
        part.Name = `LootCrate_{i}`
        part.Size = Vector3.new(3, 3, 3)
        part.Position = Vector3.new(math.cos(angle) * radius, 3, math.sin(angle) * radius)
        part.Anchored = true
        part.CanCollide = false
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(255, 195, 60)
        part.Parent = folder

        local light = Instance.new("PointLight")
        light.Color = part.Color
        light.Range = 14
        light.Brightness = 2
        light.Parent = part

        local active = true
        local conn = part.Touched:Connect(function(hit: BasePart)
            if not alive or not active then
                return
            end
            local player = Players:GetPlayerFromCharacter(hit.Parent)
            if not player then
                return
            end
            active = false
            part.Transparency = 0.85
            light.Enabled = false
            onClaim(player)
            task.delay(respawnSeconds, function()
                if not alive then
                    return
                end
                active = true
                part.Transparency = 0
                light.Enabled = true
            end)
        end)
        table.insert(connections, conn)
    end

    return {
        destroyAll = function()
            alive = false
            for _, conn in ipairs(connections) do
                conn:Disconnect()
            end
            table.clear(connections)
            folder:Destroy()
        end,
    }
end

return CrateSpawner
