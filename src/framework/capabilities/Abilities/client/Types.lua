--!strict
-- Shared client types for the Abilities skill bar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)

export type SlotView = {
    id: Cooldown.AbilityId,
    button: TextButton,
    overlay: Frame,
    cdLabel: TextLabel,
}

export type Api = {
    gui: ScreenGui?,
    slots: { [Cooldown.AbilityId]: SlotView },
    tracker: Cooldown.Tracker,
    connections: { RBXScriptConnection },
    running: boolean,
}

return {}
