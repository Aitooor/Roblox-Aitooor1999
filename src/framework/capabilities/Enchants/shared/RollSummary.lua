--!strict
-- Pure bonus aggregation and snapshot builder for Enchants.

local RollTypes = require("./RollTypes")

local RollSummary = {}

function RollSummary.rerollCost(config: RollTypes.EnchantConfig, lockedCount: number): number
    local locks = math.max(0, math.floor(lockedCount))
    return math.max(0, math.floor(config.BaseCost * (1 + locks * config.LockCostMult)))
end

function RollSummary.bonuses(config: RollTypes.EnchantConfig, slots: { RollTypes.SlotEntry }?): RollTypes.StatMap
    local totals: RollTypes.StatMap = {}
    if not slots then
        return totals
    end
    for i = 1, config.MaxSlots do
        local entry = slots[i]
        if entry then
            for stat, val in pairs(entry.Stats) do
                totals[stat] = (totals[stat] or 0) + val
            end
        end
    end
    return totals
end

function RollSummary.snapshot(
    config: RollTypes.EnchantConfig,
    slots: { RollTypes.SlotEntry }?,
    lockedMap: { [number]: boolean }?,
    coins: number
): RollTypes.EnchantSnapshot
    local lockedCount = 0
    local views: { RollTypes.SlotView } = {}
    for i = 1, config.MaxSlots do
        local locked = lockedMap ~= nil and lockedMap[i] == true
        if locked then
            lockedCount += 1
        end
        table.insert(views, {
            Slot = i,
            Locked = locked,
            Enchant = if slots then slots[i] else nil,
        })
    end
    local cost = RollSummary.rerollCost(config, lockedCount)
    return {
        MaxSlots = config.MaxSlots,
        RerollCost = cost,
        LockedCount = lockedCount,
        Coins = coins,
        CanReroll = lockedCount < config.MaxSlots and coins >= cost,
        Slots = views,
        Bonuses = RollSummary.bonuses(config, slots),
    }
end

return RollSummary
