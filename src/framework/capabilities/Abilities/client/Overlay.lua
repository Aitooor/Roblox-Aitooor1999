--!strict
-- Updates per-slot cooldown overlays and countdown labels each frame.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)
local Types = require(script.Parent.Types)

local Overlay = {}

function Overlay.updateSlots(slots: { [Cooldown.AbilityId]: Types.SlotView }, tracker: Cooldown.Tracker, now: number)
    for id, slot in pairs(slots) do
        local rem = Cooldown.remaining(tracker, id, now)
        if rem > 0 then
            local total = Cooldown.duration(id)
            local ratio = if total > 0 then math.clamp(rem / total, 0, 1) else 0
            slot.overlay.Visible = true
            slot.overlay.Size = UDim2.fromScale(1, ratio)
            slot.cdLabel.Visible = true
            slot.cdLabel.Text = `{math.ceil(rem)}s`
        else
            slot.overlay.Visible = false
            slot.cdLabel.Visible = false
        end
    end
end

return Overlay
