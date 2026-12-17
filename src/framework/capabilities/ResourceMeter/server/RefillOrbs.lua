--!strict
-- RefillOrbs (server): spawns glowing refill orbs in Workspace/MeterRefills.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local ORB_COUNT = 6
local ORB_RADIUS = 28
local ORB_HEIGHT = 3
local RESPAWN_SECONDS = 6

local RefillOrbs = {}

function RefillOrbs.spawn(meters: { any }, onRefill: (Player, any) -> ()): () -> ()
    local existing = Workspace:FindFirstChild("MeterRefills")
    if existing then
        existing:Destroy()
    end

    local folder = Instance.new("Folder")
    folder.Name = "MeterRefills"
    folder.Parent = Workspace

    local alive = true
    local connections: { RBXScriptConnection } = {}

    for index = 1, ORB_COUNT do
        local meter = meters[((index - 1) % #meters) + 1]
        local angle = ((index - 1) / ORB_COUNT) * math.pi * 2
        local part = Instance.new("Part")
        part.Name = `Refill_{meter.Id}_{index}`
        part.Shape = Enum.PartType.Ball
        part.Size = Vector3.new(2.5, 2.5, 2.5)
        part.Position = Vector3.new(math.cos(angle) * ORB_RADIUS, ORB_HEIGHT, math.sin(angle) * ORB_RADIUS)
        part.Anchored = true
        part.CanCollide = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(meter.Color[1], meter.Color[2], meter.Color[3])
        part.Parent = folder

        local light = Instance.new("PointLight")
        light.Color = part.Color
        light.Range = 12
        light.Brightness = 2
        light.Shadows = false
        light.Parent = part

        local active = true
        table.insert(
            connections,
            part.Touched:Connect(function(hit: BasePart)
                local player = if active
                        and alive
                        and hit.Parent
                    then Players:GetPlayerFromCharacter(hit.Parent)
                    else nil
                if not player then
                    return
                end
                active = false
                part.Transparency = 0.85
                light.Enabled = false
                onRefill(player, meter)
                task.delay(RESPAWN_SECONDS, function()
                    if alive and part.Parent then
                        part.Transparency = 0
                        light.Enabled = true
                        active = true
                    end
                end)
            end)
        )
    end

    return function()
        alive = false
        for _, conn in ipairs(connections) do
            conn:Disconnect()
        end
        folder:Destroy()
    end
end

return RefillOrbs
