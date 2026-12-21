--!strict
-- Computes tool damage, server-side combo (x1..x5), live HpBar updates, and break rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local Patterns = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorPatterns)
local PlayerState = require(script.Parent.PlayerState)
local FunnelTracker = require(script.Parent.FunnelTracker)
local QuestService = require(script.Parent.QuestService)

local MeteorDamage = {}
local streaks: { [Player]: { count: number, untilAt: number } } = setmetatable({}, { __mode = "k" }) :: any

local function bumpCombo(player: Player): (number, number)
    local now = os.clock()
    local cur = streaks[player]
    local count = if cur and now <= cur.untilAt then math.min(5, cur.count + 1) else 1
    streaks[player] = { count = count, untilAt = now + 3.0 }
    return count, 1 + (count - 1) * 0.12
end

local function updateHpBar(target: BasePart, hp: number, maxHp: number)
    local bb = target:FindFirstChild("HpBar")
    local bg = bb and bb:FindFirstChildOfClass("Frame")
    if not bg then
        return
    end
    local ratio = math.clamp(hp / math.max(1, maxHp), 0, 1)
    local fill = bg:FindFirstChild("Fill")
    if fill and fill:IsA("Frame") then
        fill.Size = UDim2.fromScale(ratio, 1)
    end
    local txt = bg:FindFirstChild("Txt")
    if txt and txt:IsA("TextLabel") then
        txt.Text = string.format("%d/%d", math.max(0, math.floor(hp)), maxHp)
    end
end

function MeteorDamage.toolAndDmg(p: PlayerState.Profile): (Tools.Tool, number)
    local tool = Tools.byId(p.equippedTool) or Tools.list()[1]
    local dmg = MeteorMath.hitDamage(tool.damage, p.rebirths, if p.ownedPasses.x2_damage then 2 else 1)
    return tool, math.floor(dmg * EnchantRules.dmgMult(p.toolEnchant))
end

function MeteorDamage.apply(
    player: Player,
    p: PlayerState.Profile,
    target: BasePart,
    info: any,
    dmg: number,
    remotes: { [string]: RemoteEvent },
    clearAndRespawn: (BasePart, any) -> (),
    manual: boolean?
)
    local combo, comboMult = bumpCombo(player)
    local isCrit = math.random() < 0.15
    local now = workspace:GetServerTimeNow()
    local epoch = target:GetAttribute("PatternEpoch") or now
    local phase, _, cycle = Patterns.window(now, epoch, target:GetAttribute("ZoneMult") == 3)
    info.precision = info.precision or {}
    local precise = manual and phase == "precision" and info.precision[player.UserId] ~= cycle
    if precise then
        info.precision[player.UserId] = cycle
    end
    local factor = if precise then 1.5 elseif phase == "covered" then 0.8 else 1
    local finalDmg = math.max(1, math.floor((if isCrit then dmg * 3 else dmg) * comboMult * factor))
    local broken = info.hp <= finalDmg
    remotes.HitVfx:FireClient(player, target.Position, finalDmg, info.mutId, broken, isCrit, combo)
    info.hp -= finalDmg
    updateHpBar(target, info.hp, info.maxHp)
    if not info.isMeadow then
        target.Size = Vector3.one * (3.45 + 0.75 * math.max(0, info.hp / math.max(1, info.maxHp)))
    end
    if broken then
        local journey = require(ReplicatedStorage.Games.GrowBrainrotEgg.Journey)
        journey.record(p, "smash")
        local mut = Mutations.byId(info.mutId) or Mutations.list()[1]
        local zMult = tonumber(target:GetAttribute("ZoneMult")) or 1
        PlayerState.addCoins(player, math.floor(18 * mut.mult * zMult * comboMult))
        if zMult == 3 then
            journey.record(p, "crystal")
        end
        p.passXp += 1
        p.essences[mut.id] = (p.essences[mut.id] or 0) + 1
        QuestService.record(player, "smash_20", 1)
        FunnelTracker.step(player, 2, "FirstMeteorSmashed")
        clearAndRespawn(target, info.plot)
        PlayerState.sync(player)
    end
end

return MeteorDamage
