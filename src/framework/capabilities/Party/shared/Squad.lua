--!strict
-- Pure Party squad facade: roster transitions, bonus math, and snapshots.

local SquadOps = require("./SquadOps")
local SquadTypes = require("./SquadTypes")

export type Config = SquadTypes.Config
export type Member = SquadTypes.Member
export type Party = SquadTypes.Party
export type Registry = SquadTypes.Registry
export type PartySummary = SquadTypes.PartySummary
export type Snapshot = SquadTypes.Snapshot

local Squad = {}

Squad.normalise = SquadTypes.normalise
Squad.createRegistry = SquadOps.createRegistry
Squad.createParty = SquadOps.createParty
Squad.joinParty = SquadOps.joinParty
Squad.leaveParty = SquadOps.leaveParty
Squad.bonusMultiplier = SquadOps.bonusMultiplier

function Squad.membersOf(reg: Registry, memberId: number): { number }
    local partyId = reg.memberParty[memberId]
    local party = if partyId then reg.parties[partyId] else nil
    if not party then
        return { memberId }
    end
    local ids: { number } = {}
    for _, member in ipairs(party.Members) do
        table.insert(ids, member.Id)
    end
    return ids
end

function Squad.snapshotFor(reg: Registry, config: Config, memberId: number): Snapshot
    local partyId = reg.memberParty[memberId]
    local party = if partyId then reg.parties[partyId] else nil
    local members: { Member } = {}
    if party then
        for _, member in ipairs(party.Members) do
            table.insert(members, { Id = member.Id, Name = member.Name })
        end
    end
    local summaries: { PartySummary } = {}
    for id, entry in pairs(reg.parties) do
        table.insert(summaries, {
            Id = id,
            LeaderId = entry.LeaderId,
            MemberCount = #entry.Members,
            MaxSize = config.MaxSize,
        })
    end
    table.sort(summaries, function(a: PartySummary, b: PartySummary): boolean
        return a.Id < b.Id
    end)
    local mult = SquadOps.bonusMultiplier(reg, config, memberId)
    return {
        PartyId = if party then party.Id else nil,
        LeaderId = if party then party.LeaderId else nil,
        Members = members,
        MaxSize = config.MaxSize,
        BonusMultiplier = mult,
        BonusPercent = math.round((mult - 1) * 100),
        Parties = summaries,
    }
end

return Squad
