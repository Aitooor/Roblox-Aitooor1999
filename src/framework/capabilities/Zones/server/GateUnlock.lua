--!strict
-- GateUnlock: handles coin-gated persistent zone unlocking, touch debouncing,
-- and player unlock state queries.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gates = require(ReplicatedStorage.Framework.Capability.Zones.Gates)

local GateUnlock = {}

function GateUnlock.new(
    persistence: any,
    economy: any,
    gates: { Gates.Gate },
    unlocked: any,
    unlockedEvent: RemoteEvent
)
    local debounce: { [Player]: { [string]: boolean } } = {}

    local function unlockedIdsFor(player: Player): { string }
        local ids: { string } = {}
        for _, gate in ipairs(gates) do
            if persistence.hasReward(player, Gates.unlockKey(gate)) then
                table.insert(ids, gate.Id)
            end
        end
        return ids
    end

    local function tryUnlock(player: Player, gate: Gates.Gate): boolean
        local key = Gates.unlockKey(gate)
        if persistence.hasReward(player, key) then
            return false
        end
        local ok = Gates.canUnlock(gate, false, economy.get(player))
        if not ok then
            return false
        end

        economy.add(player, -gate.Cost, `zone_{gate.Id}`)
        persistence.markReward(player, key)
        unlocked:fire(player, gate.Id)
        unlockedEvent:FireClient(player, gate.Id)
        return true
    end

    local function bindTouch(part: Part, gate: Gates.Gate)
        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player then
                return
            end
            debounce[player] = debounce[player] or {}
            if debounce[player][gate.Id] then
                return
            end
            debounce[player][gate.Id] = true
            tryUnlock(player, gate)
            task.delay(0.5, function()
                if debounce[player] then
                    debounce[player][gate.Id] = nil
                end
            end)
        end)
    end

    local function clearPlayer(player: Player)
        debounce[player] = nil
    end

    return {
        unlockedIdsFor = unlockedIdsFor,
        tryUnlock = tryUnlock,
        bindTouch = bindTouch,
        clearPlayer = clearPlayer,
    }
end

return GateUnlock
