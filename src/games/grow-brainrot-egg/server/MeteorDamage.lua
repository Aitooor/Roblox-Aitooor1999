--!strict
-- Computes tool damage and applies hit VFX, rewards, and respawn for plot meteors.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local MeteorMath = require(ReplicatedStorage.Games.GrowBrainrotEgg.MeteorMath)
local Mutations = require(ReplicatedStorage.Games.GrowBrainrotEgg.Mutations)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local PlayerState = require(script.Parent.PlayerState)
local FunnelTracker = require(script.Parent.FunnelTracker)
local QuestService = require(script.Parent.QuestService)

local MeteorDamage = {}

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
    clearAndRespawn: (BasePart, any) -> ()
)
    local isCrit = math.random() < 0.15
    local finalDmg = if isCrit then dmg * 3 else dmg
    remotes.HitVfx:FireClient(player, target.Position, finalDmg, info.mutId, info.hp <= finalDmg, isCrit)
    info.hp -= finalDmg
    target.Size = Vector3.one * (3.45 + 0.75 * math.max(0, info.hp / info.maxHp))
    if info.hp <= 0 then
        local mut = Mutations.byId(info.mutId) or Mutations.list()[1]
        PlayerState.addCoins(player, 18 * mut.mult)
        p.passXp += 1
        p.essences[mut.id] = (p.essences[mut.id] or 0) + 1
        QuestService.record(player, "smash_20", 1)
        FunnelTracker.step(player, 2, "FirstMeteorSmashed")
        clearAndRespawn(target, info.plot)
        PlayerState.sync(player)
    end
end

return MeteorDamage
