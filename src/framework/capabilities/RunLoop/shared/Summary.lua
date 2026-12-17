--!strict
-- Pure run summary formatting for RunLoop: no Roblox APIs, deterministic, unit-tested.

local Summary = {}

export type RunStats = {
    wave: number,
    kills: number,
    coins: number,
    durationSeconds: number,
}

export type FormattedSummary = {
    title: string,
    waveLine: string,
    killsLine: string,
    coinsLine: string,
    durationLine: string,
}

local function nonNegativeInt(value: any, fallback: number): number
    if type(value) == "number" and value >= 0 then
        return math.floor(value)
    end
    return fallback
end

local function nonNegativeNumber(value: any, fallback: number): number
    if type(value) == "number" and value >= 0 then
        return value
    end
    return fallback
end

function Summary.normalise(raw: any): RunStats
    if type(raw) ~= "table" then
        return {
            wave = 1,
            kills = 0,
            coins = 0,
            durationSeconds = 0,
        }
    end
    return {
        wave = math.max(1, nonNegativeInt(raw.wave, 1)),
        kills = nonNegativeInt(raw.kills, 0),
        coins = nonNegativeInt(raw.coins, 0),
        durationSeconds = nonNegativeNumber(raw.durationSeconds, 0),
    }
end

function Summary.formatDuration(seconds: number): string
    local total = math.floor(nonNegativeNumber(seconds, 0))
    local mins = math.floor(total / 60)
    local secs = total % 60
    return string.format("%d:%02d", mins, secs)
end

function Summary.format(raw: any): FormattedSummary
    local stats = Summary.normalise(raw)
    return {
        title = "RUN ENDED",
        waveLine = `Wave Reached: {stats.wave}`,
        killsLine = `Enemies Defeated: {stats.kills}`,
        coinsLine = `Coins Earned: {stats.coins}`,
        durationLine = `Time Survived: {Summary.formatDuration(stats.durationSeconds)}`,
    }
end

return Summary
