--!strict
-- Pure timed boost catalog, snapshot, and multiplier math.

local Timers = {}

export type Boost = {
    Id: string,
    Title: string,
    Stat: string,
    Multiplier: number,
    Duration: number,
    CostCoins: number,
}

export type ActiveBoost = {
    Id: string,
    Stat: string,
    Multiplier: number,
    ExpiresAt: number,
}

Timers.DEFAULT_CATALOG = {
    { Id = "double_coins", Title = "2x Coins (60s)", Stat = "Coins", Multiplier = 2, Duration = 60, CostCoins = 50 },
    { Id = "double_xp", Title = "2x XP (60s)", Stat = "XP", Multiplier = 2, Duration = 60, CostCoins = 50 },
    { Id = "speed_surge", Title = "1.5x Speed (45s)", Stat = "Speed", Multiplier = 1.5, Duration = 45, CostCoins = 40 },
    { Id = "lucky_clover", Title = "2x Luck (60s)", Stat = "Luck", Multiplier = 2, Duration = 60, CostCoins = 75 },
} :: { Boost }

function Timers.catalog(config: any): { Boost }
    if type(config) == "table" and type(config.Boosts) == "table" and type(config.Boosts.Catalog) == "table" then
        return config.Boosts.Catalog :: { Boost }
    end
    return Timers.DEFAULT_CATALOG
end

function Timers.find(catalog: { Boost }, id: string): Boost?
    for _, boost in ipairs(catalog) do
        if boost.Id == id then
            return boost
        end
    end
    return nil
end

function Timers.prune(active: { [string]: ActiveBoost }, now: number): { [string]: ActiveBoost }
    local nextActive: { [string]: ActiveBoost } = {}
    for id, entry in pairs(active) do
        if entry.ExpiresAt > now then
            nextActive[id] = entry
        end
    end
    return nextActive
end

function Timers.activate(active: { [string]: ActiveBoost }, boost: Boost, now: number): { [string]: ActiveBoost }
    local nextActive = Timers.prune(active, now)
    local existing = nextActive[boost.Id]
    local baseTime = if existing and existing.ExpiresAt > now then existing.ExpiresAt else now
    nextActive[boost.Id] = {
        Id = boost.Id,
        Stat = boost.Stat,
        Multiplier = boost.Multiplier,
        ExpiresAt = baseTime + boost.Duration,
    }
    return nextActive
end

function Timers.multiplier(active: { [string]: ActiveBoost }, stat: string, now: number): number
    local total = 1
    for _, entry in pairs(active) do
        if entry.Stat == stat and entry.ExpiresAt > now then
            total *= entry.Multiplier
        end
    end
    return total
end

function Timers.snapshot(catalog: { Boost }, active: { [string]: ActiveBoost }, now: number): { any }
    local rows: { any } = {}
    for _, boost in ipairs(catalog) do
        local entry = active[boost.Id]
        local rem = if entry then math.max(0, math.ceil(entry.ExpiresAt - now)) else 0
        table.insert(rows, {
            Id = boost.Id,
            Title = boost.Title,
            Stat = boost.Stat,
            Multiplier = boost.Multiplier,
            Duration = boost.Duration,
            CostCoins = boost.CostCoins,
            Remaining = rem,
        })
    end
    return rows
end

return Timers
