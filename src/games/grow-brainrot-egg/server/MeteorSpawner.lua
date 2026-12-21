--!strict
-- Spawns plot meteorites/crystals and validates player hits on the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local PlayerState = require(script.Parent.PlayerState)
local PlotBuilder = require(script.Parent.PlotBuilder)

local Events = require(script.Parent.RetentionEvents)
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
    local luck = if plot.owner then PlayerState.luck(PlayerState.get(plot.owner)) else 1
    for i = 1, 3 do
        local name = "Meteor_" .. tostring(i)
        if not plot.folder:FindFirstChild(name) then
            local mut = Mutations.roll(function()
                return rng:NextNumber()
            end, luck, Events.currentBonus())
            local part = require(script.Parent.MeteorPart)(plot, name, i, mut)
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
        if info and not info.isBoss and info.plot.owner ~= player then
            return
        end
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
        local dmg = MeteorMath.hitDamage(tool.damage, p.rebirths, if p.ownedPasses.x2_damage then 2 else 1)
        local broken = not info.isBoss and info.hp <= dmg
        remotes.HitVfx:FireClient(player, target.Position, dmg, info.mutId, broken)
        if info.isBoss then
            onBossHit(player, dmg)
            return
        end
        info.hp -= dmg
        target.Size = Vector3.one * (3.45 + 0.75 * math.max(0, info.hp / info.maxHp))
        if info.hp <= 0 then
            local mut = Mutations.byId(info.mutId) or Mutations.list()[1]
            PlayerState.addCoins(player, 18 * mut.mult)
            p.passXp += 1
            p.essences[mut.id] = (p.essences[mut.id] or 0) + 1
            meteors[target] = nil
            target:Destroy()
            MeteorSpawner.spawnOnPlot(info.plot)
            PlayerState.sync(player)
        end
    end)
end

return MeteorSpawner
