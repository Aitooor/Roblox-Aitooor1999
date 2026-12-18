--!strict
-- StateSync (server/Gacha): builds and deduplicates Gacha/State payloads per player.

local PITY_COUNTER = "gacha_pity"

local StateSync = {}

export type Deps = {
    persistence: any,
    economy: any,
    spec: any,
    percentages: any,
    stateEvent: RemoteEvent,
}

function StateSync.new(deps: Deps)
    local persistence = deps.persistence
    local economy = deps.economy
    local spec = deps.spec
    local percentages = deps.percentages
    local stateEvent = deps.stateEvent

    local sent: { [Player]: string } = {}

    local function pityOf(player: Player): number
        return persistence.get(player).stats[PITY_COUNTER] or 0
    end

    local function buildPayload(player: Player): (string, { [string]: any })
        local coins = economy.get(player)
        local pity = pityOf(player)
        local signature = `{coins}:{pity}:{spec.Cost}`
        return signature,
            {
                Cost = spec.Cost,
                Coins = coins,
                Pity = pity,
                PityThreshold = spec.PityThreshold,
                PityRarity = spec.PityRarity,
                Percentages = percentages,
            }
    end

    local function push(player: Player)
        local signature, payload = buildPayload(player)
        if sent[player] == signature then
            return
        end
        sent[player] = signature
        stateEvent:FireClient(player, payload)
    end

    local function clear(player: Player)
        sent[player] = nil
    end

    return {
        pityOf = pityOf,
        push = push,
        clear = clear,
    }
end

return StateSync
