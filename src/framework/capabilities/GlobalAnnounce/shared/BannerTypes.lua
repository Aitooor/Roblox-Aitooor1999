--!strict
-- BannerTypes: tier definitions (color, duration, priority) for global announcement banners.

export type Tier = { Color: { number }, Duration: number, Priority: number }
export type Item = {
    tier: string,
    title: string,
    message: string,
    color: { number },
    duration: number,
    priority: number,
}

local BannerTypes = {}

BannerTypes.Tiers = {
    info = { Color = { 90, 170, 255 }, Duration = 4, Priority = 1 },
    epic = { Color = { 170, 90, 255 }, Duration = 5, Priority = 2 },
    legendary = { Color = { 255, 190, 40 }, Duration = 6, Priority = 3 },
    mythic = { Color = { 255, 60, 90 }, Duration = 7, Priority = 4 },
    secret = { Color = { 30, 255, 220 }, Duration = 8, Priority = 5 },
    robux = { Color = { 80, 220, 120 }, Duration = 6, Priority = 3 },
} :: { [string]: Tier }

BannerTypes.Order = { "info", "epic", "legendary", "mythic", "secret", "robux" }

return BannerTypes
