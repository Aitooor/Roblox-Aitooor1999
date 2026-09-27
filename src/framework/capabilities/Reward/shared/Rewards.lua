--!strict
-- Pure reward table: which reward a crossed milestone earns. The id is what the
-- profile records, so a reward is paid exactly once even if the milestone is replayed.

local Rewards = {}

export type Table = { [number]: { coins: number } }
export type Granted = { id: string, coins: number }

function Rewards.forMilestones(milestones: { number }, table_: Table): { Granted }
    if type(table_) ~= "table" then
        error("the reward table must be a table", 2)
    end
    local granted: { Granted } = {}
    for _, milestone in ipairs(milestones) do
        local entry = table_[milestone]
        if entry ~= nil then
            if type(entry) ~= "table" or type(entry.coins) ~= "number" or entry.coins < 0 then
                error(`milestone {milestone} has an invalid reward`, 2)
            end
            table.insert(granted, { id = `milestone_{milestone}`, coins = entry.coins })
        end
    end
    return granted
end

return Rewards
