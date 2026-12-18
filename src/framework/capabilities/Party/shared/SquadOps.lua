--!strict
-- Pure party roster operations, bonus math, and snapshot builders.

local SquadTypes = require("./SquadTypes")

type Config = SquadTypes.Config
type Member = SquadTypes.Member
type Party = SquadTypes.Party
type Registry = SquadTypes.Registry
type PartySummary = SquadTypes.PartySummary
type Snapshot = SquadTypes.Snapshot

local DEFAULT_MAX_SIZE = 4

local SquadOps = {}

function SquadOps.createRegistry(): Registry
    return {
        nextId = 1,
        parties = {} :: { [string]: Party },
        memberParty = {} :: { [number]: string },
    }
end

function SquadOps.createParty(reg: Registry, leaderId: number, leaderName: string): (string?, string?)
    if reg.memberParty[leaderId] ~= nil then
        return nil, "already in a party"
    end
    local partyId = "party-" .. tostring(reg.nextId)
    reg.nextId += 1
    reg.parties[partyId] = {
        Id = partyId,
        LeaderId = leaderId,
        Members = { { Id = leaderId, Name = leaderName } },
    }
    reg.memberParty[leaderId] = partyId
    return partyId, nil
end

function SquadOps.joinParty(
    reg: Registry,
    partyId: string,
    memberId: number,
    memberName: string,
    maxSize: number?
): (boolean, string?)
    if reg.memberParty[memberId] ~= nil then
        return false, "already in a party"
    end
    local party = reg.parties[partyId]
    if not party then
        return false, "party not found"
    end
    local limit = if type(maxSize) == "number" and maxSize >= 1 then math.floor(maxSize) else DEFAULT_MAX_SIZE
    if #party.Members >= limit then
        return false, "party is full"
    end
    table.insert(party.Members, { Id = memberId, Name = memberName })
    reg.memberParty[memberId] = partyId
    return true, nil
end

function SquadOps.leaveParty(reg: Registry, memberId: number): (boolean, string?)
    local partyId = reg.memberParty[memberId]
    if not partyId then
        return false, "not in a party"
    end
    reg.memberParty[memberId] = nil
    local party = reg.parties[partyId]
    if not party then
        return true, nil
    end
    for i, member in ipairs(party.Members) do
        if member.Id == memberId then
            table.remove(party.Members, i)
            break
        end
    end
    if #party.Members == 0 then
        reg.parties[partyId] = nil
    elseif party.LeaderId == memberId then
        party.LeaderId = party.Members[1].Id
    end
    return true, nil
end

function SquadOps.bonusMultiplier(reg: Registry, config: Config, memberId: number): number
    local partyId = reg.memberParty[memberId]
    local party = if partyId then reg.parties[partyId] else nil
    local size = if party then #party.Members else 1
    local extra = math.max(0, size - 1)
    local bonus = math.min(config.MaxBonus, extra * config.BonusPerMember)
    return 1 + bonus
end

return SquadOps
