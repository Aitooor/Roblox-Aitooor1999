--!strict
-- Shared types and configuration normalisation for Party squads.

export type Config = {
    MaxSize: number,
    BonusPerMember: number,
    MaxBonus: number,
}

export type Member = {
    Id: number,
    Name: string,
}

export type Party = {
    Id: string,
    LeaderId: number,
    Members: { Member },
}

export type Registry = {
    nextId: number,
    parties: { [string]: Party },
    memberParty: { [number]: string },
}

export type PartySummary = {
    Id: string,
    LeaderId: number,
    MemberCount: number,
    MaxSize: number,
}

export type Snapshot = {
    PartyId: string?,
    LeaderId: number?,
    Members: { Member },
    MaxSize: number,
    BonusMultiplier: number,
    BonusPercent: number,
    Parties: { PartySummary },
}

local DEFAULTS: Config = {
    MaxSize = 4,
    BonusPerMember = 0.10,
    MaxBonus = 0.40,
}

local SquadTypes = {}

local function positiveInt(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 1 then
        return math.floor(value)
    end
    return fallback
end

local function nonNegative(value: any, fallback: number): number
    if type(value) == "number" and value == value and value >= 0 then
        return value
    end
    return fallback
end

function SquadTypes.normalise(config: any): Config
    local raw: any = nil
    if type(config) == "table" then
        raw = if type(config.Party) == "table" then config.Party else config
    end
    if type(raw) ~= "table" then
        return table.clone(DEFAULTS)
    end
    return {
        MaxSize = positiveInt(raw.MaxSize, DEFAULTS.MaxSize),
        BonusPerMember = nonNegative(raw.BonusPerMember, DEFAULTS.BonusPerMember),
        MaxBonus = nonNegative(raw.MaxBonus, DEFAULTS.MaxBonus),
    }
end

return SquadTypes
