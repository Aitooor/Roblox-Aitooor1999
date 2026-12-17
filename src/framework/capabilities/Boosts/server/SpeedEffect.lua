--!strict
-- Applies and restores Humanoid.WalkSpeed for active Speed boosts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Timers = require(ReplicatedStorage.Framework.Capability.Boosts.Timers)

local BASE_SPEED_ATTR = "BoostsBaseWalkSpeed"

return function(player: Player, active: { [string]: Timers.ActiveBoost }, now: number)
    local char = player.Character
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if not hum then
        return
    end
    local base = hum:GetAttribute(BASE_SPEED_ATTR)
    if type(base) ~= "number" then
        base = hum.WalkSpeed
        hum:SetAttribute(BASE_SPEED_ATTR, base)
    end
    hum.WalkSpeed = (base :: number) * Timers.multiplier(active, "Speed", now)
end
