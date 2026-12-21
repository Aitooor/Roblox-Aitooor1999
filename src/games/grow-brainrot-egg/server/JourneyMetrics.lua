--!strict
local Analytics = game:GetService("AnalyticsService")
return function(plr: Player, p: any, key: string)
    if p.milestoneTimes[key] then
        return
    end
    local elapsed = math.max(0, os.time() - p.joinTime) + (p.playedSeconds or 0)
    p.milestoneTimes[key] = elapsed
    plr:SetAttribute(key .. "Seconds", elapsed)
    pcall(function()
        Analytics:LogCustomEvent(plr, key .. "Seconds", elapsed)
    end)
end
