--!strict
-- Killbricks and jump pads for the server-side Obby course.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Course = require(ReplicatedStorage.Framework.Capability.Obby.Course)
local Parts = require(script.Parent.Parts)

local Obstacles = {}

local function getPlayerFromHit(hit: BasePart): (Player?, Instance?)
    local character = hit.Parent
    local player = if character then Players:GetPlayerFromCharacter(character) else nil
    return player, character
end

function Obstacles.buildKillbricks(
    killbricks: { Course.Killbrick },
    folder: Folder,
    debounce: { [Player]: boolean },
    onKill: (Player) -> ()
)
    for _, killbrick in ipairs(killbricks) do
        local part = Parts.makePart(`Killbrick_{killbrick.Id}`, killbrick.Position, killbrick.Size, folder)
        part.Color = Color3.fromRGB(255, 65, 45)
        part.Material = Enum.Material.Neon
        part.Touched:Connect(function(hit: BasePart)
            local player = getPlayerFromHit(hit)
            if not player or debounce[player] then
                return
            end
            debounce[player] = true
            onKill(player)
            task.delay(0.5, function()
                debounce[player] = nil
            end)
        end)
    end
end

function Obstacles.buildJumpPads(jumpPads: { Course.JumpPad }, folder: Folder, debounce: { [Player]: boolean })
    for _, jumpPad in ipairs(jumpPads) do
        local part = Parts.makePart(`JumpPad_{jumpPad.Id}`, jumpPad.Position, jumpPad.Size, folder)
        part.Color = Color3.fromRGB(80, 255, 175)
        part.Material = Enum.Material.Neon
        part.Touched:Connect(function(hit: BasePart)
            local player, character = getPlayerFromHit(hit)
            if not player or debounce[player] or not character then
                return
            end
            local root = character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                debounce[player] = true
                local vel = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(vel.X, jumpPad.BoostVelocity, vel.Z)
                task.delay(0.35, function()
                    debounce[player] = nil
                end)
            end
        end)
    end
end

return Obstacles
