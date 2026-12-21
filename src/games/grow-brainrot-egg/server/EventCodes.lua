--!strict
-- UTC timestamps. A zero expiry keeps a launch code active until removed.
local offers = { RELEASE = { spins = 3, expires = 0 }, METEOR = { spins = 2, expires = 0 } }
return function(p: any, value: any, now: number): boolean
    if type(value) ~= "string" or #value > 32 then
        return false
    end
    local code = string.upper(string.match(value, "^%s*([%w_]+)%s*$") or "")
    local offer = offers[code]
    if not offer or p.codes[code] or (offer.expires > 0 and now >= offer.expires) then
        return false
    end
    p.codes[code] = true
    p.freeSpins += offer.spins
    return true
end
