--!strict
-- Pure ranking: the order, the places and the ties. No Roblox API, so the rules a
-- player sees are the ones under test.
--
-- `top` and `place` share one definition of a place: one more than the number of
-- strictly better scores, so two players on the same score share a place and the
-- order stays stable between refreshes.

local Board = {}

export type Entry = {
    UserId: string,
    Score: number,
    Place: number,
}

local function validate(entries: any): { { UserId: string, Score: number } }
    if type(entries) ~= "table" then
        error("the board must be a list of entries", 2)
    end
    local seen: { [string]: boolean } = {}
    local list: { { UserId: string, Score: number } } = {}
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

function Board.top(entries: { Entry }, limit: number): { Entry }
    if type(limit) ~= "number" or limit % 1 ~= 0 or limit <= 0 then
        error("the limit must be a positive whole number", 2)
    end

    local list = validate(entries)
    type Plain = { UserId: string, Score: number }
    table.sort(list, function(a: Plain, b: Plain): boolean
        if a.Score ~= b.Score then
            return a.Score > b.Score
        end
        return a.UserId < b.UserId
    end)

    local top: { Entry } = {}
    for index = 1, math.min(limit, #list) do
        local entry = list[index]
        local better = 0
        for other = 1, index - 1 do
            if list[other].Score > entry.Score then
                better += 1
            end
        end
        top[index] = { UserId = entry.UserId, Score = entry.Score, Place = better + 1 }
    end
    return top
end

-- The place a score would take, or nil when it falls past `limit` — the caller only
-- holds one page, so claiming a precise place beyond it would be a lie.
function Board.place(entries: { Entry }, score: number, limit: number?): number?
    if type(score) ~= "number" or score ~= score then
        error("the score must be a number", 2)
    end
    local better = 0
    for _, entry in ipairs(validate(entries)) do
        if entry.Score > score then
            better += 1
        end
    end

    local place = better + 1
    if limit ~= nil then
        if type(limit) ~= "number" or limit % 1 ~= 0 or limit <= 0 then
            error("the limit must be a positive whole number", 2)
        end
        if place > limit then
            return nil
        end
    end
    return place
end

return Board
