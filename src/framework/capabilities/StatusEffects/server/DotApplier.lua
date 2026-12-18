--!strict
-- DotApplier (server): applies DoT tick damage to a player's Humanoid when alive.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Effects = require(ReplicatedStorage.Framework.Capability.StatusEffects.Effects)

return function(player: Player, ticks: { Effects.DotTick })
    local char = if #ticks > 0 then player.Character else nil
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if not hum or hum.Health <= 0 then
        return
    end
    local total = 0
    for _, dot in ipairs(ticks) do
        total += dot.Damage
    end
    if total > 0 then
        hum:TakeDamage(total)
    end
end
