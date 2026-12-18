--!strict
-- Banner: pure config normalisation, message building and FIFO queue helpers.

local BannerTypes = require("./BannerTypes")

export type Item = BannerTypes.Item
export type Config = { MaxQueue: number, Tiers: { [string]: BannerTypes.Tier } }

local MAX_TEXT = 120
local Banner = {}

local function clampNum(raw: any, lo: number, hi: number, fallback: number): number
    if type(raw) ~= "number" or raw ~= raw then
        return fallback
    end
    return math.clamp(raw, lo, hi)
end

function Banner.normalise(config: any): Config
    local raw = if type(config) == "table" then config.GlobalAnnounce else nil
    local tiers: { [string]: BannerTypes.Tier } = {}
    local over = if type(raw) == "table" and type(raw.Tiers) == "table" then raw.Tiers else {}
    for name, base in BannerTypes.Tiers do
        local o = if type(over[name]) == "table" then over[name] else {}
        tiers[name] = {
            Color = base.Color,
            Duration = clampNum(o.Duration, 1, 30, base.Duration),
            Priority = base.Priority,
        }
    end
    local maxQueue = if type(raw) == "table" then raw.MaxQueue else nil
    return { MaxQueue = math.round(clampNum(maxQueue, 1, 50, 8)), Tiers = tiers }
end

local function clean(text: any): string
    return string.sub(if type(text) == "string" then text else "", 1, MAX_TEXT)
end

function Banner.build(config: Config?, tier: any, title: any, message: any, actorName: string?): Item
    local tiers = if config then config.Tiers else BannerTypes.Tiers
    local key = if type(tier) == "string" and tiers[tier] then tier else "info"
    local def = tiers[key]
    local body = clean(message)
    if type(actorName) == "string" and actorName ~= "" then
        body = string.sub(actorName, 1, 32) .. " " .. body
    end
    return {
        tier = key,
        title = clean(title),
        message = body,
        color = def.Color,
        duration = def.Duration,
        priority = def.Priority,
    }
end

function Banner.enqueue(queue: { Item }, item: Item, maxQueue: number?): { Item }
    table.insert(queue, item)
    local cap = maxQueue or 8
    while #queue > cap do
        table.remove(queue, 1)
    end
    return queue
end

function Banner.dequeue(queue: { Item }): Item?
    return table.remove(queue, 1)
end

return Banner
