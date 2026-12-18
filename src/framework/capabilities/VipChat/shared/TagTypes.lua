--!strict
-- Shared types and default constants for VipChat rank/prestige tags.

export type Tag = {
    Label: string,
    Color: { number },
}

export type Tier = {
    Min: number,
    Label: string,
    Color: { number },
}

export type Config = {
    Counter: string,
    Tiers: { Tier },
}

local TagTypes = {}

TagTypes.DEFAULT_COUNTER = "prestige"

TagTypes.DEFAULT_TIERS = {
    { Min = 0, Label = "ROOKIE", Color = { 180, 190, 210 } },
    { Min = 10, Label = "WARRIOR", Color = { 90, 200, 255 } },
    { Min = 50, Label = "LEGEND", Color = { 255, 195, 65 } },
} :: { Tier }

return TagTypes
