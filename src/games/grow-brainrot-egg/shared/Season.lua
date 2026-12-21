--!strict
local Season = { tiers = 20, step = 10 }

function Season.key(tier: number, premium: boolean): string
    return (if premium then "p" else "f") .. tier
end

function Season.reward(tier: number, premium: boolean): (string, number)
    if tier % 5 == 0 then
        return if premium then "secret_glitch_egg" else "neon_egg", 1
    end
    return if premium then "crystal_egg" else "meteor_egg", 1 + math.floor(tier / 5)
end

function Season.claim(p: any, tier: any, premium: any): boolean
    if type(tier) ~= "number" or tier % 1 ~= 0 or tier < 1 or tier > Season.tiers then
        return false
    end
    if type(premium) ~= "boolean" or (premium and not p.passPremium) or p.passXp < tier * Season.step then
        return false
    end
    local key = Season.key(tier, premium)
    if p.seasonClaims[key] then
        return false
    end
    local egg, count = Season.reward(tier, premium)
    p.eggs[egg] = (p.eggs[egg] or 0) + count
    p.seasonClaims[key] = true
    return true
end

function Season.upgrade(p: any, key: string)
    if key == "season_pass_premium" and not p.passPremium then
        p.passPremium = true
        p.ownedAvatars[7] = true
    elseif key == "skip_pass_tier" and p.passXp < Season.step * Season.tiers then
        p.passXp += Season.step
    else
        -- Compensate receipts already in flight when the track was completed.
        p.eggs.secret_glitch_egg = (p.eggs.secret_glitch_egg or 0) + 1
    end
end

return Season
