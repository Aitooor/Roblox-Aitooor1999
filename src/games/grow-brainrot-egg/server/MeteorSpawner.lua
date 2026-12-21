--!strict
-- Spawns plot meteorites/crystals and validates player hits on the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local PlayerState = require(script.Parent.PlayerState)
local PlotBuilder = require(script.Parent.PlotBuilder)

local MeteorSpawner = {}
local meteors: { [BasePart]: { hp: number, maxHp: number, mutId: string, plot: PlotBuilder.Plot, isBoss: boolean } } =
    {}
local rng = Random.new()

function MeteorSpawner.registerBoss(part: BasePart, hp: number)
    meteors[part] = { hp = hp, maxHp = hp, mutId = "galaxy", plot = nil :: any, isBoss = true }
end

function MeteorSpawner.clearBoss(part: BasePart)
    meteors[part] = nil
end

function MeteorSpawner.spawnOnPlot(plot: PlotBuilder.Plot)
    for i = 1, 3 do
        local name = "Meteor_" .. tostring(i)
        if not plot.folder:FindFirstChild(name) then
            local mut = Mutations.roll(function()
                return rng:NextNumber()
            end, 1, 1)
            local part = Instance.new("Part")
            part.Name = name
            part.Shape = Enum.PartType.Ball
            part.Size = Vector3.new(4.2, 4.2, 4.2)
            part.Position = plot.meteorZone + Vector3.new((i - 2) * 5.2, 0, math.sin(i * 1.4) * 4)
            part.Anchored = true
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
            part:SetAttribute("MutationId", mut.id)
            part:SetAttribute("IsMeteor", true)
            part.Parent = plot.folder
            local maxHp = math.floor(25 * mut.mult)
            meteors[part] = { hp = maxHp, maxHp = maxHp, mutId = mut.id, plot = plot, isBoss = false }
        end
    end
end

local function assignPlot(player: Player)
    local plot = PlotBuilder.assign(player)
    if plot then
        MeteorSpawner.spawnOnPlot(plot)
    end
end

function MeteorSpawner.start(remotes: { [string]: RemoteEvent }, onBossHit: (Player, number) -> ())
    Players.PlayerAdded:Connect(assignPlot)
    for _, player in ipairs(Players:GetPlayers()) do
        assignPlot(player)
    end
    remotes.HitMeteor.OnServerEvent:Connect(function(player: Player, target: any)
        if typeof(target) ~= "Instance" or not target:IsA("BasePart") then
            return
        end
        local info = meteors[target]
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
        if not info or not target.Parent or not hrp or (hrp.Position - target.Position).Magnitude > 36 then
            return
        end
        local p = PlayerState.get(player)
        local tool = Tools.byId(p.equippedTool) or Tools.list()[1]
        local now = os.clock()
        if now - p.lastHit < tool.cooldown * 0.8 then
            return
        end
        p.lastHit = now
        local dmg = MeteorMath.hitDamage(tool.damage, p.rebirths, 1)
        remotes.HitVfx:FireClient(player, target.Position, dmg, info.mutId)
        if info.isBoss then
            onBossHit(player, dmg)
            return
        end
        info.hp -= dmg
        if info.hp <= 0 then
            local mut = Mutations.byId(info.mutId) or Mutations.list()[1]
            PlayerState.addCoins(player, 18 * mut.mult)
            p.essences[mut.id] = (p.essences[mut.id] or 0) + 1
            meteors[target] = nil
            target:Destroy()
            MeteorSpawner.spawnOnPlot(info.plot)
            PlayerState.sync(player)
        end
    end)
end

return MeteorSpawner
