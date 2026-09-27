--!strict
-- Pure ranking: the order, the ties and a player's place. No Roblox API, so the rules a
-- player sees are the ones under test.

local Board = {}

export type Entry = {
    UserId: string,
    Score: number,
}

local function validate(entries: any): { Entry }
    if type(entries) ~= "table" then
        error("the board must be a list of entries", 2)
    end
    local seen: { [string]: boolean } = {}
    local list: { Entry } = {}
    for index, entry in ipairs(entries :: { any }) do
        if type(entry) ~= "table" or type(entry.UserId) ~= "string" or entry.UserId == "" then
            error(`entry #{index} needs a UserId`, 2)
        end
        if type(entry.Score) ~= "number" or entry.Score ~= entry.Score then
            error(`entry #{index} needs a numeric Score`, 2)
        end
        if seen[entry.UserId] then
            error(`the same player appears twice: {entry.UserId}`, 2)
        end
        seen[entry.UserId] = true
        table.insert(list, { UserId = entry.UserId, Score = entry.Score })
    end
    return list
end

-- Highest score first; a tie breaks on the id, so the order never shuffles.
function Board.top(entries: { Entry }, limit: number): { Entry }
    if type(limit) ~= "number" or limit % 1 ~= 0 or limit <= 0 then
        error("the limit must be a positive whole number", 2)
    end

    local list = validate(entries)
    table.sort(list, function(a: Entry, b: Entry): boolean
        if a.Score ~= b.Score then
            return a.Score > b.Score
        end
        return a.UserId < b.UserId
    end)

    local top: { Entry } = {}
    for index = 1, math.min(limit, #list) do
        top[index] = list[index]
    end
    return top
end

-- Competition ranking: a place is one more than the number of strictly better scores,
-- so two players on the same score share a place.
function Board.place(entries: { Entry }, score: number): number
    if type(score) ~= "number" or score ~= score then
        error("the score must be a number", 2)
    end
    local better = 0
    for _, entry in ipairs(validate(entries)) do
        if entry.Score > score then
            better += 1
        end
    end
    return better + 1
end

return Board
