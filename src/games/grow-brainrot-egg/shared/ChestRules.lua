--!strict
-- Pure definitions and claim validation for plaza Free and VIP reward chests.

export type ChestSpec = {
    id: string,
    cooldown: number,
    vipOnly: boolean,
    baseCoins: number,
    eggId: string,
    spins: number,
    label: string,
}

local function make(id: string, cd: number, vip: boolean, coins: number, egg: string, spins: number, label: string)
    return { id = id, cooldown = cd, vipOnly = vip, baseCoins = coins, eggId = egg, spins = spins, label = label }
end

local CHESTS: { ChestSpec } = {
    make("free_chest", 3600, false, 500, "meteor_egg", 1, "Free Chest"),
    make("vip_chest", 1800, true, 2500, "neon_egg", 2, "VIP Chest"),
}

local ChestRules = {}

function ChestRules.list(): { ChestSpec }
    return CHESTS
end

function ChestRules.byId(id: string): ChestSpec?
    for _, spec in ipairs(CHESTS) do
        if spec.id == id then
            return spec
        end
    end
    return nil
end

function ChestRules.timeLeft(lastClaim: number?, now: number, cooldown: number): number
    return if lastClaim == nil then 0 else math.max(0, cooldown - (now - lastClaim))
end

function ChestRules.canClaim(p: any, id: string, now: number): (boolean, number, string?)
    local spec = ChestRules.byId(id)
    if not spec then
        return false, 0, "unknown"
    end
    local isVip = p ~= nil and p.ownedPasses ~= nil and p.ownedPasses.vip == true
    if spec.vipOnly and not isVip then
        return false, 0, "vip"
    end
    local claims = if p ~= nil and type(p.chestClaims) == "table" then p.chestClaims else nil
    local left = ChestRules.timeLeft(if claims then claims[id] else nil, now, spec.cooldown)
    return left == 0, left, if left > 0 then "cooldown" else nil
end

function ChestRules.coinReward(spec: ChestSpec, rebirths: number): number
    return math.floor(spec.baseCoins * (1 + math.max(0, rebirths) * 0.5))
end

return ChestRules
