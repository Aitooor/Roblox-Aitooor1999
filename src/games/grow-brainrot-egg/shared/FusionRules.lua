--!strict
-- Pure Brainrot fusion chain, stack grouping, and atomic 3-to-1 upgrade rules.
export type CreatureLike = { creatureId: string, mutationId: string, baseCps: number }
export type FusionStack = {
    creatureId: string,
    mutationId: string,
    nextMutationId: string,
    count: number,
    ready: boolean,
}
local FusionRules = {}
FusionRules.REQUIRED = 3
FusionRules.CHAIN = { "normal", "gold", "ice", "neon", "rainbow", "galaxy", "glitch" }
local NEXT_BY_ID: { [string]: string } = {}
for i = 1, #FusionRules.CHAIN - 1 do
    NEXT_BY_ID[FusionRules.CHAIN[i]] = FusionRules.CHAIN[i + 1]
end
function FusionRules.nextMutation(mutationId: string): string?
    return NEXT_BY_ID[mutationId]
end
function FusionRules.isAnnouncementTier(mutationId: string): boolean
    return mutationId == "galaxy" or mutationId == "glitch"
end
function FusionRules.groupStacks(creatures: { CreatureLike }): { FusionStack }
    local byKey: { [string]: FusionStack }, out: { FusionStack } = {}, {}
    for _, c in ipairs(creatures) do
        local nextMut = NEXT_BY_ID[c.mutationId]
        if nextMut then
            local key = c.creatureId .. "\0" .. c.mutationId
            local s = byKey[key]
            if not s then
                s = {
                    creatureId = c.creatureId,
                    mutationId = c.mutationId,
                    nextMutationId = nextMut,
                    count = 0,
                    ready = false,
                }
                byKey[key] = s
                table.insert(out, s)
            end
            s.count += 1
            s.ready = s.count >= FusionRules.REQUIRED
        end
    end
    table.sort(out, function(a, b)
        if a.ready ~= b.ready then
            return a.ready
        end
        return if a.count ~= b.count then a.count > b.count else a.creatureId < b.creatureId
    end)
    return out
end
function FusionRules.canFuse(creatures: { CreatureLike }, creatureId: string, mutationId: string): (boolean, string?)
    local nextMut, matches = NEXT_BY_ID[mutationId], 0
    if not nextMut then
        return false, nil
    end
    for _, c in ipairs(creatures) do
        if c.creatureId == creatureId and c.mutationId == mutationId then
            matches += 1
            if matches >= FusionRules.REQUIRED then
                return true, nextMut
            end
        end
    end
    return false, nil
end
function FusionRules.apply(
    creatures: { CreatureLike },
    creatureId: string,
    mutationId: string,
    creatureBaseCps: number,
    nextMult: number
): (boolean, { CreatureLike }, CreatureLike?)
    local nextMut = NEXT_BY_ID[mutationId]
    if not nextMut or creatureBaseCps <= 0 or nextMult <= 0 then
        return false, creatures, nil
    end
    local out: { CreatureLike }, removed = {}, 0
    for _, c in ipairs(creatures) do
        if removed < FusionRules.REQUIRED and c.creatureId == creatureId and c.mutationId == mutationId then
            removed += 1
        else
            table.insert(out, c)
        end
    end
    if removed < FusionRules.REQUIRED then
        return false, creatures, nil
    end
    local up: CreatureLike = { creatureId = creatureId, mutationId = nextMut, baseCps = creatureBaseCps * nextMult }
    table.insert(out, up)
    return true, out, up
end
return FusionRules
