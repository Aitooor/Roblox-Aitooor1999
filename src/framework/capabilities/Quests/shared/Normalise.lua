--!strict
-- Normalises and validates configured quest lists, falling back to defaults.

local Types = require("./Types")

local Normalise = {}

local DEFAULTS: { Types.Quest } = {
    {
        Id = "defeat_enemies",
        Title = "Defeat 10 enemies",
        Counter = "enemies_killed",
        Target = 10,
        RewardCoins = 50,
    },
    {
        Id = "clear_waves",
        Title = "Clear 3 waves",
        Counter = "waves_cleared",
        Target = 3,
        RewardCoins = 100,
    },
    {
        Id = "collect_orbs",
        Title = "Collect 25 orbs",
        Counter = "orbs",
        Target = 25,
        RewardCoins = 40,
    },
}

local function whole(value: any, label: string, minimum: number): number
    if type(value) ~= "number" or value ~= value or value % 1 ~= 0 or value < minimum then
        error(`{label} must be a whole number of at least {minimum}`, 3)
    end
    return value
end

local function nonEmpty(value: any, label: string): string
    if type(value) ~= "string" or value == "" then
        error(`{label} must be a non-empty string`, 3)
    end
    return value
end

local function normaliseQuest(raw: any): Types.Quest
    if type(raw) ~= "table" then
        error("quest entry must be a table", 3)
    end
    local id = nonEmpty(raw.Id, "quest Id")
    local counter = nonEmpty(raw.Counter, `quest {id} Counter`)
    if counter == "coins" then
        error(`quest {id}: Counter cannot be "coins"`, 3)
    end
    local title = if raw.Title ~= nil
        then nonEmpty(raw.Title, `quest {id} Title`)
        elseif raw.Name ~= nil then nonEmpty(raw.Name, `quest {id} Name`)
        else id
    local target = whole(raw.Target, `quest {id} Target`, 1)
    local reward = whole(if raw.RewardCoins == nil then 25 else raw.RewardCoins, `quest {id} RewardCoins`, 0)
    return {
        Id = id,
        Title = title,
        Counter = counter,
        Target = target,
        RewardCoins = reward,
    }
end

function Normalise.quests(config: any): { Types.Quest }
    local rawList: any = nil
    if type(config) == "table" and type(config.Quests) == "table" then
        if type(config.Quests.List) == "table" then
            rawList = config.Quests.List
        elseif type(config.Quests.Quests) == "table" then
            rawList = config.Quests.Quests
        elseif #config.Quests > 0 then
            rawList = config.Quests
        end
    end

    local source = if rawList ~= nil then rawList else DEFAULTS
    local result: { Types.Quest } = {}
    local seen: { [string]: boolean } = {}
    for _, entry in ipairs(source) do
        local quest = normaliseQuest(entry)
        if seen[quest.Id] then
            error(`duplicate quest id: {quest.Id}`, 2)
        end
        seen[quest.Id] = true
        table.insert(result, quest)
    end
    return result
end

return Normalise
