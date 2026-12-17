--!strict
-- GateBuilder (server): spawns glowing checkpoint arch gates in Workspace/CourseGates.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Course = require(ReplicatedStorage.Framework.Capability.Checkpoints.Course)

local GateBuilder = {}

local FOLDER_NAME = "CourseGates"
local folder: Folder? = nil
local connections: { RBXScriptConnection } = {}

local function makeArchPart(name: string, size: Vector3, pos: Vector3, color: Color3, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = pos
    part.Color = color
    part.Material = Enum.Material.Neon
    part.Anchored = true
    part.CanCollide = false
    part.Parent = parent
    return part
end

function GateBuilder.spawn(gates: { Course.GateSpec }, onTouch: (player: Player, index: number) -> ())
    GateBuilder.destroyAll()

    local root = Instance.new("Folder")
    root.Name = FOLDER_NAME
    root.Parent = Workspace
    folder = root

    for _, gate in ipairs(gates) do
        local pos = Vector3.new(gate.Position[1], gate.Position[2], gate.Position[3])
        local color = if gate.Index == #gates then Color3.fromRGB(255, 205, 65) else Color3.fromRGB(80, 220, 255)
        local model = Instance.new("Model")
        model.Name = `Gate_{gate.Index}`
        model.Parent = root

        makeArchPart("LeftPillar", Vector3.new(1.5, 10, 1.5), pos + Vector3.new(-5, 3, 0), color, model)
        makeArchPart("RightPillar", Vector3.new(1.5, 10, 1.5), pos + Vector3.new(5, 3, 0), color, model)
        makeArchPart("TopBeam", Vector3.new(11.5, 1.5, 1.5), pos + Vector3.new(0, 8, 0), color, model)

        local sensor = makeArchPart("Sensor", Vector3.new(8.5, 8, 2), pos + Vector3.new(0, 3, 0), color, model)
        sensor.Transparency = 0.72

        local conn = sensor.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if player then
                onTouch(player, gate.Index)
            end
        end)
        table.insert(connections, conn)
    end
end

function GateBuilder.destroyAll()
    for _, conn in ipairs(connections) do
        conn:Disconnect()
    end
    connections = {}
    if folder then
        folder:Destroy()
        folder = nil
    end
end

return GateBuilder
