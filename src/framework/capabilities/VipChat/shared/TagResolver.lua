--!strict
-- Pure VipChat rank/prestige tag tier resolver.

local TagTypes = require("./TagTypes")

export type Tag = TagTypes.Tag
export type Tier = TagTypes.Tier

local TagResolver = {}

function TagResolver.resolve(value: number, tiers: { Tier }?): Tag
    local list = if tiers and #tiers > 0 then tiers else TagTypes.DEFAULT_TIERS
    local best: Tier? = nil
    local lowest: Tier = list[1]

    for _, tier in ipairs(list) do
        if tier.Min < lowest.Min then
            lowest = tier
        end
        if value >= tier.Min and (not best or tier.Min >= best.Min) then
            best = tier
        end
    end

    local chosen = best or lowest
    return {
        Label = chosen.Label,
        Color = table.clone(chosen.Color),
    }
end

return TagResolver
