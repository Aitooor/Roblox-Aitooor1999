--!strict
-- Pure daily UTC quest catalog, progress tracking, and claim validation.
export type QuestDef = {
    id: string,
    titleKey: string,
    target: number,
    coins: number,
    freeSpins: number,
    eggId: string?,
    eggQty: number,
}
export type QuestStatus = QuestDef & { progress: number, ready: boolean, claimed: boolean }

local Quests = {}
local function q(id: string, target: number, coins: number, spins: number, eggId: string?, eggQty: number): QuestDef
    return {
        id = id,
        titleKey = "quest_" .. id,
        target = target,
        coins = coins,
        freeSpins = spins,
        eggId = eggId,
        eggQty = eggQty,
    }
end

local LIST: { QuestDef } = {
    q("smash_20", 20, 2500, 1, nil, 0),
    q("hatch_5", 5, 0, 1, "meteor_egg", 1),
    q("boss_10", 10, 0, 0, "crystal_egg", 1),
    q("fuse_1", 1, 5000, 2, nil, 0),
}
local BY_ID: { [string]: QuestDef } = {}
for _, item in ipairs(LIST) do
    BY_ID[item.id] = item
end

function Quests.list(): { QuestDef }
    return LIST
end
function Quests.byId(id: string): QuestDef?
    return BY_ID[id]
end
function Quests.dayOf(now: number): number
    return math.floor(now / 86400)
end

function Quests.ensureDay(p: any, now: number): boolean
    local day = Quests.dayOf(now)
    if p.questDay ~= day or type(p.questProgress) ~= "table" or type(p.claimedQuests) ~= "table" then
        p.questDay, p.questProgress, p.claimedQuests = day, {}, {}
        return true
    end
    return false
end

function Quests.increment(p: any, questId: string, amount: number?, now: number): number
    local def = BY_ID[questId]
    if not def then
        return 0
    end
    Quests.ensureDay(p, now)
    local delta = if type(amount) == "number" and amount > 0 then math.floor(amount) else 1
    local nextVal = math.min(def.target, (p.questProgress[questId] or 0) + delta)
    p.questProgress[questId] = nextVal
    return nextVal
end

function Quests.canClaim(p: any, questId: string, now: number): boolean
    local def = BY_ID[questId]
    if not def then
        return false
    end
    Quests.ensureDay(p, now)
    return not p.claimedQuests[questId] and (p.questProgress[questId] or 0) >= def.target
end

function Quests.claim(p: any, questId: string, now: number): QuestDef?
    if not Quests.canClaim(p, questId, now) then
        return nil
    end
    p.claimedQuests[questId] = true
    return BY_ID[questId]
end

function Quests.summary(p: any, now: number): { QuestStatus }
    Quests.ensureDay(p, now)
    local out: { QuestStatus } = {}
    for _, def in ipairs(LIST) do
        local prog = math.min(def.target, p.questProgress[def.id] or 0)
        local claimed = p.claimedQuests[def.id] == true
        local row: QuestStatus = table.clone(def) :: any
        row.progress, row.ready, row.claimed = prog, not claimed and prog >= def.target, claimed
        table.insert(out, row)
    end
    return out
end

return Quests
