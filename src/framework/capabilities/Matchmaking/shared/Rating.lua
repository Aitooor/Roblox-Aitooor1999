--!strict
-- Pure Elo/MMR rating and N-team balancing math: no Roblox APIs, deterministic, unit-tested.

local Rating = {}

export type Entry = {
    Id: string,
    Rating: number,
}

Rating.DEFAULT_RATING = 1000
Rating.DEFAULT_K_FACTOR = 32

local function assertNumber(value: any, label: string): number
    if type(value) ~= "number" or value ~= value then
        error(`{label} must be a valid number`, 3)
    end
    return value
end

function Rating.expectedScore(ratingA: number, ratingB: number): number
    local a = assertNumber(ratingA, "ratingA")
    local b = assertNumber(ratingB, "ratingB")
    return 1 / (1 + 10 ^ ((b - a) / 400))
end

function Rating.updateElo(ratingA: number, ratingB: number, scoreA: number, kFactor: number?): (number, number)
    local a = assertNumber(ratingA, "ratingA")
    local b = assertNumber(ratingB, "ratingB")
    local score = assertNumber(scoreA, "scoreA")
    if score < 0 or score > 1 then
        error("scoreA must be between 0 and 1", 2)
    end
    local k = if kFactor == nil then Rating.DEFAULT_K_FACTOR else assertNumber(kFactor, "kFactor")
    if k < 0 then
        error("kFactor must be non-negative", 2)
    end

    local expectedA = Rating.expectedScore(a, b)
    local delta = k * (score - expectedA)
    return math.round(a + delta), math.round(b - delta)
end

function Rating.balanceTeams(entries: { Entry }, teamCount: number?): { { Entry } }
    if type(entries) ~= "table" then
        error("entries must be a list", 2)
    end
    local count = if teamCount == nil then 2 else math.floor(assertNumber(teamCount, "teamCount"))
    if count < 1 then
        error("teamCount must be at least 1", 2)
    end

    local teams: { { Entry } } = {}
    local totals: { number } = {}
    for index = 1, count do
        teams[index] = {}
        totals[index] = 0
    end

    local sorted = table.clone(entries)
    table.sort(sorted, function(left: Entry, right: Entry): boolean
        if left.Rating ~= right.Rating then
            return left.Rating > right.Rating
        end
        return left.Id < right.Id
    end)

    for _, entry in ipairs(sorted) do
        local bestTeam = 1
        for teamIndex = 2, count do
            if
                totals[teamIndex] < totals[bestTeam]
                or (totals[teamIndex] == totals[bestTeam] and #teams[teamIndex] < #teams[bestTeam])
            then
                bestTeam = teamIndex
            end
        end
        table.insert(teams[bestTeam], entry)
        totals[bestTeam] += entry.Rating
    end

    return teams
end

return Rating
