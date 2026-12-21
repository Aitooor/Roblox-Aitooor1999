--!strict
-- Magnetic gold coin orb bursts that pop from broken meteors and zip into the player.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local CoinOrbs = {}
local started = false

local function spawnOrb(origin: Vector3, index: number)
    local orb = Instance.new("Part")
    orb.Name, orb.Shape, orb.Size = "CoinOrb", Enum.PartType.Ball, Vector3.new(0.75, 0.75, 0.75)
    orb.Anchored, orb.CanCollide, orb.CanTouch, orb.CanQuery = true, false, false, false
    orb.Color, orb.Material = Color3.fromRGB(255, 214, 62), Enum.Material.Neon
    orb.Position, orb.Parent = origin, Workspace

    local ang = (index - 1) * (math.pi * 2 / 5)
    local popPos = origin + Vector3.new(math.cos(ang) * 3.8, 3.2, math.sin(ang) * 3.8)
    TweenService
        :Create(orb, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = popPos })
        :Play()

    task.delay(0.17, function()
        local char = Players.LocalPlayer.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
        if root and orb.Parent then
            local tw = TweenService:Create(
                orb,
                TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Position = root.Position, Size = Vector3.new(0.25, 0.25, 0.25) }
            )
            tw:Play()
            tw.Completed:Wait()
        end
        if orb.Parent then
            orb:Destroy()
        end
    end)
end

function CoinOrbs.start(remotes: { [string]: RemoteEvent })
    if started then
        return
    end
    started = true
    remotes.HitVfx.OnClientEvent:Connect(function(pos: any, _dmg: any, _mut: any, killed: any)
        if killed == true and typeof(pos) == "Vector3" then
            for i = 1, 5 do
                spawnOrb(pos, i)
            end
        end
    end)
end

return CoinOrbs
