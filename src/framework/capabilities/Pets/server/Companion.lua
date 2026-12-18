--!strict
-- Spawns, follows and removes the floating companion of a player.

local RunService = game:GetService("RunService")

local Model = require(script.Parent.Model)
local Primitive = require(script.Parent.Primitive)
local Types = require(script.Parent.Types)

local Companion = {}

function Companion.destroy(env: Types.Env, player: Player)
    local existing = env.companions[player]
    if existing then
        existing.model:Destroy()
        env.companions[player] = nil
    end
end

function Companion.spawn(env: Types.Env, player: Player, pet: any)
    Companion.destroy(env, player)
    local character = player.Character
    local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
    local start: CFrame? = if root and root:IsA("BasePart") then root.CFrame * CFrame.new(3, 2.2, 2.5) else nil
    env.companions[player] = Model.fromKit(env, player, pet, start) or Primitive.build(env, player, pet, start)
end

function Companion.follow(env: Types.Env): RBXScriptConnection
    return RunService.Heartbeat:Connect(function(dt: number)
        local alpha = math.clamp(dt * 7, 0, 1)
        local bob = math.sin(os.clock() * 3) * 0.45
        for player, companion in pairs(env.companions) do
            local character = player.Character
            local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
            if root and root:IsA("BasePart") then
                local target = root.CFrame * CFrame.new(3, 2.2 + bob, 2.5)
                local current = companion.currentCFrame or target
                local nextCFrame = current:Lerp(target, alpha)
                companion.currentCFrame = nextCFrame

                if companion.isCustomModel then
                    companion.model:PivotTo(nextCFrame)
                elseif companion.body and companion.leftEye and companion.rightEye then
                    local size = companion.pet.Size
                    companion.body.CFrame = nextCFrame
                    companion.leftEye.CFrame = nextCFrame * CFrame.new(-size * 0.22, size * 0.12, -size * 0.48)
                    companion.rightEye.CFrame = nextCFrame * CFrame.new(size * 0.22, size * 0.12, -size * 0.48)
                end
            end
        end
    end)
end

return Companion
