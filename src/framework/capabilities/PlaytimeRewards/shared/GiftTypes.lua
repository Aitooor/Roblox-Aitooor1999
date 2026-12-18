--!strict
-- Pure playtime-gift types and default milestone definitions. No Roblox API.

export type Gift = {
    Id: string,
    Title: string,
    Seconds: number,
    Coins: number,
}

export type GiftSnapshot = {
    Id: string,
    Title: string,
    Seconds: number,
    Coins: number,
    Unlocked: boolean,
    Claimed: boolean,
    Claimable: boolean,
    RemainingSeconds: number,
}

local GiftTypes = {}

GiftTypes.DEFAULT = {
    { Id = "gift_60", Title = "1 Min Gift", Seconds = 60, Coins = 25 },
    { Id = "gift_180", Title = "3 Min Gift", Seconds = 180, Coins = 50 },
    { Id = "gift_300", Title = "5 Min Gift", Seconds = 300, Coins = 100 },
    { Id = "gift_600", Title = "10 Min Gift", Seconds = 600, Coins = 200 },
    { Id = "gift_900", Title = "15 Min Gift", Seconds = 900, Coins = 400 },
} :: { Gift }

return GiftTypes
