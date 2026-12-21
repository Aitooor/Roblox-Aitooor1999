--!strict
-- Spawns plot meteorites/crystals and validates player hits on the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local MeteorDamage = require(script.Parent.MeteorDamage)
local PlayerState = require(script.Parent.PlayerState)
local PlotBuilder = require(script.Parent.PlotBuilder)
local Events = require(script.Parent.RetentionEvents)

local MeteorSpawner = {}
type MeteorInfo = { hp: number, maxHp: number, mutId: string, plot: PlotBuilder.Plot, isBoss: boolean }
local meteors: { [BasePart]: MeteorInfo } = {}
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

function MeteorSpawner.findPlotMeteor(plot: PlotBuilder.Plot): BasePart?
    for part, info in pairs(meteors) do
        if not info.isBoss and info.plot == plot and part.Parent then
            return part
        end
    end
    return nil
end

function MeteorSpawner.damagePlot(
    player: Player,
    p: PlayerState.Profile,
    target: BasePart,
    dmg: number,
    remotes: { [string]: RemoteEvent }
)
    local info = meteors[target]
    if info and not info.isBoss and target.Parent then
        MeteorDamage.apply(player, p, target, info, dmg, remotes, function(part: BasePart, plot: PlotBuilder.Plot)
            meteors[part] = nil
            part:Destroy()
            MeteorSpawner.spawnOnPlot(plot)
        end)
    end
end
function MeteorSpawner.start(remotes: { [string]: RemoteEvent }, onBossHit: (Player, number) -> ())
    local function assign(plr: Player)
        local plot = PlotBuilder.assign(plr)
        if plot then
            MeteorSpawner.spawnOnPlot(plot)
        end
    end
    Players.PlayerAdded:Connect(assign)
    for _, plr in ipairs(Players:GetPlayers()) do
        assign(plr)
    end
    remotes.HitMeteor.OnServerEvent:Connect(function(player: Player, target: any)
        local info = if typeof(target) == "Instance" and target:IsA("BasePart") then meteors[target] else nil
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if not info or not target.Parent or not hrp or (hrp.Position - target.Position).Magnitude > 36 then
            return
        end
        if not info.isBoss and info.plot.owner ~= player then
            return
        end
        local p = PlayerState.get(player)
        local tool, dmg = MeteorDamage.toolAndDmg(p)
        if os.clock() - p.lastHit < tool.cooldown * 0.8 then
            return
        end
        p.lastHit = os.clock()
        if info.isBoss then
            remotes.HitVfx:FireClient(player, target.Position, dmg, info.mutId, false)
            onBossHit(player, dmg)
        else
            MeteorSpawner.damagePlot(player, p, target, dmg, remotes)
        end
    end)
end

return MeteorSpawner
