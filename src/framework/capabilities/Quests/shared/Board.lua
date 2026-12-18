--!strict
-- Pure quest board maths: normalises configured quests, checks claim eligibility,
-- and builds deterministic snapshots for the client.

local Evaluator = require("./Evaluator")
local Normalise = require("./Normalise")
local Types = require("./Types")

local Board = {}

export type Quest = Types.Quest
export type Row = Types.Row

function Board.normalise(config: any): { Quest }
    return Normalise.quests(config)
end

function Board.find(quests: { Quest }, id: string): Quest?
    for _, quest in ipairs(quests) do
        if quest.Id == id then
            return quest
        end
    end
    return nil
end

function Board.rewardKey(quest: Quest): string
    return `quest_{quest.Id}`
end

function Board.progress(quest: Quest, count: number): number
    return Evaluator.progress(quest, count)
end

function Board.canClaim(quest: Quest, count: number, claimed: boolean): (boolean, string?)
    return Evaluator.canClaim(quest, count, claimed)
end

function Board.snapshot(quests: { Quest }, counts: { [string]: number }, claimedMap: { [string]: boolean }): { Row }
    return Evaluator.snapshot(quests, counts, claimedMap)
end

return Board
