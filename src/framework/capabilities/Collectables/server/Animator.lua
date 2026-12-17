--!strict
-- The bobbing loop: only orbs a player can see are animated, at a bounded rate.

local Players = game:GetService("Players")

local Animator = {}

local function playerRoots(): { Vector3 }
    local roots: { Vector3 } = {}
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") then
            table.insert(roots, root.Position)
        end
    end
    return roots
end

function Animator.start(api: any)
    task.spawn(function()
        while api.isRunning() do
            task.wait(api.animationSeconds)

            -- A world of a thousand orbs must not cost a thousand writes a frame.
            local roots = playerRoots()
            if #roots == 0 then
                continue
            end

            local reach = api.animationRadius
            local now = os.clock()
            for _, record in ipairs(api.items) do
                for _, position in ipairs(roots) do
                    if (position - record.base).Magnitude <= reach then
                        local bob = math.sin(now * 2 + record.phase) * 0.6
                        record.part.CFrame = CFrame.new(record.base + Vector3.new(0, bob, 0))
                        break
                    end
                end
            end
        end
    end)
end

return Animator
