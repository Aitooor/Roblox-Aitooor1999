--!strict
-- Magnetic gold coin + mutation essence crystal orbs that burst from broken meteors.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)

local CoinOrbs = {}
local started = false

local function spawnOrb(origin: Vector3, index: number, total: number, color: Color3, isEssence: boolean)
    local orb = Instance.new("Part")
    orb.Name = if isEssence then "EssenceOrb" else "CoinOrb"
    orb.Shape = if isEssence then Enum.PartType.Block else Enum.PartType.Ball
    orb.Size = if isEssence then Vector3.new(0.65, 0.95, 0.65) else Vector3.new(0.75, 0.75, 0.75)
    orb.Anchored, orb.CanCollide, orb.CanTouch, orb.CanQuery = true, false, false, false
    orb.Color, orb.Material = color, Enum.Material.Neon
    orb.Position, orb.Parent = origin, Workspace

    local ang = (index - 1) * (math.pi * 2 / total) + (if isEssence then 0.4 else 0)
    local dist = if isEssence then 4.6 else 3.6
    local popPos = origin + Vector3.new(math.cos(ang) * dist, if isEssence then 4.1 else 3.1, math.sin(ang) * dist)
    TweenService
        :Create(orb, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = popPos })
        :Play()

    task.delay(0.19, function()
        local char = Players.LocalPlayer.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
        if root and orb.Parent then
            local tw = TweenService:Create(
                orb,
                TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                { Position = root.Position, Size = Vector3.new(0.2, 0.2, 0.2) }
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
    remotes.HitVfx.OnClientEvent:Connect(function(pos: any, _dmg: any, mutId: any, killed: any)
        if killed == true and typeof(pos) == "Vector3" then
            local gold = Color3.fromRGB(255, 214, 62)
            for i = 1, 5 do
                spawnOrb(pos, i, 5, gold, false)
            end
            local mut = if type(mutId) == "string" then Mutations.byId(mutId) else nil
            local mCol = if mut
                then Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
                else Color3.fromRGB(166, 98, 255)
            for i = 1, 3 do
                spawnOrb(pos, i, 3, mCol, true)
            end
        end
    end)
end

return CoinOrbs
