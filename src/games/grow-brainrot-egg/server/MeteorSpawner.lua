--!strict
-- Tracks open-world Meadow Meteors, plot meteors, Boss hits, and active-tap CRIT x2 bonus.

local Players = game:GetService("Players")
local Mutations = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.Mutations)
local MeadowMeteors, MeteorDamage = require(script.Parent.MeadowMeteors), require(script.Parent.MeteorDamage)
local PlayerState, PlotBuilder = require(script.Parent.PlayerState), require(script.Parent.PlotBuilder)
local Events = require(script.Parent.RetentionEvents)

local MeteorSpawner = {}
local meteors: { [BasePart]: any }, bossCallback: ((Player, number) -> ())?, rng = {}, nil, Random.new()

function MeteorSpawner.registerBoss(part: BasePart, hp: number)
    part:SetAttribute("PatternEpoch", workspace:GetServerTimeNow())
    meteors[part] = { hp = hp, maxHp = hp, mutId = "galaxy", isBoss = true }
end
function MeteorSpawner.clearBoss(part: BasePart)
    meteors[part] = nil
end
local function spawnMeadow(idx: number)
    local part, info = MeadowMeteors(idx)
    part:SetAttribute("PatternEpoch", workspace:GetServerTimeNow())
    meteors[part] = info
end

function MeteorSpawner.spawnOnPlot(plot: PlotBuilder.Plot)
    local luck = if plot.owner then PlayerState.luck(PlayerState.get(plot.owner)) else 1
    for i = 1, 3 do
        local name = "Meteor_" .. tostring(i)
        if not plot.folder:FindFirstChild(name) then
            local mut = Mutations.roll(function()
                return rng:NextNumber()
            end, luck, Events.currentBonus())
            local hp = math.floor(25 * mut.mult)
            local part = require(script.Parent.MeteorPart)(plot, name, i, mut)
            part:SetAttribute("PatternEpoch", workspace:GetServerTimeNow())
            meteors[part] = { hp = hp, maxHp = hp, mutId = mut.id, plot = plot }
        end
    end
end

function MeteorSpawner.findNearest(pos: Vector3, maxDist: number): BasePart?
    local best, bestD = nil, maxDist
    for part in pairs(meteors) do
        if part.Parent and (part.Position - pos).Magnitude < bestD then
            best, bestD = part, (part.Position - pos).Magnitude
        end
    end
    return best
end

function MeteorSpawner.damageAny(
    plr: Player,
    p: PlayerState.Profile,
    target: BasePart,
    dmg: number,
    remotes: any,
    manual: boolean?
)
    local info = meteors[target]
    if not info or not target.Parent then
        return
    end
    if info.isBoss then
        remotes.HitVfx:FireClient(plr, target.Position, dmg, info.mutId, false, false)
        return bossCallback and bossCallback(plr, dmg)
    end
    MeteorDamage.apply(plr, p, target, info, dmg, remotes, function(part: BasePart, plot: any)
        local wasMeadow, idx = info.isMeadow, info.idx
        meteors[part] = nil
        part:Destroy()
        if wasMeadow and idx then
            spawnMeadow(idx)
        elseif plot then
            MeteorSpawner.spawnOnPlot(plot)
        end
    end, manual)
end

function MeteorSpawner.start(remotes: { [string]: RemoteEvent }, onBossHit: (Player, number) -> ())
    bossCallback = onBossHit
    for i = 1, 12 do
        spawnMeadow(i)
    end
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
    remotes.HitMeteor.OnServerEvent:Connect(function(plr: Player, target: any)
        local info = if typeof(target) == "Instance" and target:IsA("BasePart") then meteors[target] else nil
        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
        if not info or not target.Parent or not hrp or (hrp.Position - target.Position).Magnitude > 32 then
            return
        end
        local p, tool, dmg = PlayerState.get(plr), MeteorDamage.toolAndDmg(PlayerState.get(plr))
        if os.clock() - p.lastHit >= tool.cooldown * 0.7 then
            p.lastHit = os.clock()
            MeteorSpawner.damageAny(plr, p, target, dmg * 2, remotes, true)
        end
    end)
end

return MeteorSpawner
