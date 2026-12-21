--!strict
-- Pure catalog and progress helpers for permanent Mastery / Achievement goals.

export type MasteryMetric = "totalEarned" | "collection" | "rebirths" | "avatars"
export type MasteryReward = { coins: number?, eggId: string?, eggCount: number?, spins: number? }
export type MasterySpec = { id: string, metric: MasteryMetric, goal: number, label: string, reward: MasteryReward }
export type MasteryStatus = { progress: number, goal: number, claimed: boolean, ready: boolean }

local function m(id: string, metric: MasteryMetric, goal: number, label: string, reward: MasteryReward): MasterySpec
    return { id = id, metric = metric, goal = goal, label = label, reward = reward }
end

local SPECS: { MasterySpec } = {
    m("earn_10k", "totalEarned", 10000, "Earn 10K", { coins = 1500 }),
    m("earn_250k", "totalEarned", 250000, "Earn 250K", { coins = 25000, eggId = "crystal_egg", eggCount = 1 }),
    m("collect_10", "collection", 10, "10 Species", { coins = 3000, spins = 2 }),
    m("rebirth_1", "rebirths", 1, "1st Rebirth", { eggId = "neon_egg", eggCount = 1 }),
    m("rebirth_5", "rebirths", 5, "5 Rebirths", { eggId = "secret_glitch_egg", eggCount = 1, spins = 3 }),
    m("avatars_3", "avatars", 3, "3 Avatars", { coins = 5000, spins = 2 }),
}

local BY_ID: { [string]: MasterySpec } = {}
for _, spec in ipairs(SPECS) do
    BY_ID[spec.id] = spec
end

local function countTruthy(tbl: any): number
    local n = 0
    for _, v in pairs(if type(tbl) == "table" then tbl else {}) do
        n += if v then 1 else 0
    end
    return n
end

local MasteryCatalog = {}
function MasteryCatalog.list(): { MasterySpec }
    return SPECS
end
function MasteryCatalog.byId(id: string): MasterySpec?
    return BY_ID[id]
end

function MasteryCatalog.progress(p: any, spec: MasterySpec): number
    if type(p) ~= "table" then
        return 0
    end
    if spec.metric == "totalEarned" then
        return math.floor(tonumber(p.totalEarned) or 0)
    elseif spec.metric == "rebirths" then
        return math.floor(tonumber(p.rebirths) or 0)
    end
    return countTruthy(if spec.metric == "collection" then p.collection else p.ownedAvatars)
end

function MasteryCatalog.canClaim(p: any, id: string): boolean
    local spec = BY_ID[id]
    if not spec or type(p) ~= "table" then
        return false
    end
    local claimed = type(p.claimedMastery) == "table" and p.claimedMastery[id] == true
    return not claimed and MasteryCatalog.progress(p, spec) >= spec.goal
end

function MasteryCatalog.summary(p: any): { [string]: MasteryStatus }
    local out: { [string]: MasteryStatus } = {}
    local cMap = if type(p) == "table" and type(p.claimedMastery) == "table" then p.claimedMastery else nil
    for _, s in ipairs(SPECS) do
        local prog, c = MasteryCatalog.progress(p, s), cMap ~= nil and cMap[s.id] == true
        out[s.id] = { progress = math.min(prog, s.goal), goal = s.goal, claimed = c, ready = not c and prog >= s.goal }
    end
    return out
end

return MasteryCatalog
