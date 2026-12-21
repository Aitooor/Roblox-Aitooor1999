--!strict
-- Pure gameplay math (no Roblox APIs, no sibling requires).

local MeteorMath = {}

export type BossReward = { coins: number, bonusEggs: number, rank: number }

function MeteorMath.rebirthMultiplier(rebirthCount: number): number
    return 1 + math.max(0, math.floor(rebirthCount)) * 0.5
end

function MeteorMath.rebirthCost(rebirthCount: number): number
    return math.floor(5000 * (2.6 ^ math.max(0, math.floor(rebirthCount))))
end

function MeteorMath.hitDamage(toolDamage: number, rebirthCount: number, comboMult: number?): number
    local combo = if type(comboMult) == "number" and comboMult > 0 then comboMult else 1
    return math.max(1, math.floor(toolDamage * MeteorMath.rebirthMultiplier(rebirthCount) * combo))
end

function MeteorMath.creatureCps(baseCps: number, mutationMult: number, rebirthCount: number): number
    local safeBase = if type(baseCps) == "number" then baseCps else 1
    local safeMut = if type(mutationMult) == "number" then mutationMult else 1
    return math.max(1, math.floor(safeBase * safeMut * MeteorMath.rebirthMultiplier(rebirthCount)))
end

function MeteorMath.bossRewards(damageMap: { [string]: number }, baseReward: number): { [string]: BossReward }
    local ranked: { { key: string, dmg: number } } = {}
    local totalDmg = 0
    for key, dmg in pairs(damageMap) do
        if dmg > 0 then
            totalDmg += dmg
            table.insert(ranked, { key = key, dmg = dmg })
        end
    end
    table.sort(ranked, function(a, b)
        return a.dmg > b.dmg
    end)
    local out: { [string]: BossReward } = {}
    if totalDmg <= 0 then
        return out
    end
    for rank, entry in ipairs(ranked) do
        local coins = math.max(math.floor(baseReward * 0.2), math.floor(baseReward * (0.35 + entry.dmg / totalDmg)))
        local bonusEggs = if rank == 1 then 3 elseif rank == 2 then 2 elseif rank == 3 then 1 else 0
        out[entry.key] = { coins = coins, bonusEggs = bonusEggs, rank = rank }
    end
    return out
end

local function pick<T>(items: { T }, wf: (T) -> number, rng: () -> number): T
    local total = 0
    for _, item in ipairs(items) do
        total += math.max(0, wf(item))
    end
    local target, acc = rng() * total, 0
    for _, item in ipairs(items) do
        acc += math.max(0, wf(item))
        if target <= acc then
            return item
        end
    end
    return items[#items]
end

function MeteorMath.hatchRoll(
    egg: any,
    creatures: { any },
    mutations: { any },
    rng: () -> number,
    luckMult: number?,
    essenceId: string?
)
    local luck = if type(luckMult) == "number" and luckMult > 0 then luckMult else 1
    local rarity = pick({ "Common", "Rare", "Epic", "Mythic", "Secret" }, function(r: string): number
        local w = egg.rarityWeights[r] or 0
        return if r == "Epic" or r == "Mythic" or r == "Secret" then w * luck else w
    end, rng)
    local pool: { any } = {}
    for _, c in ipairs(creatures) do
        if c.rarity == rarity then
            table.insert(pool, c)
        end
    end
    local creature = pick(if #pool > 0 then pool else creatures, function(c: any): number
        return c.weight
    end, rng)
    local mut: any = nil
    for _, m in ipairs(mutations) do
        if essenceId and m.id == essenceId then
            mut = m
        end
    end
    mut = mut
        or pick(mutations, function(m: any): number
            return if m.id == "normal" then m.weight else m.weight * luck
        end, rng)
    return { creatureId = creature.id, mutationId = mut.id, cps = MeteorMath.creatureCps(creature.baseCps, mut.mult, 0) }
end

return MeteorMath
