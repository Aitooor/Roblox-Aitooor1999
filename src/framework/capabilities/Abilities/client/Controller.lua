--!strict
-- Binds button activations, Shift/Q/E keybinds, server cooldown state, and render updates.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Cooldown = require(ReplicatedStorage.Framework.Capability.Abilities.Cooldown)
local Overlay = require(script.Parent.Overlay)
local Types = require(script.Parent.Types)

local KEYBINDS: { [Enum.KeyCode]: Cooldown.AbilityId } = {
    [Enum.KeyCode.LeftShift] = "Dash",
    [Enum.KeyCode.Q] = "Shockwave",
    [Enum.KeyCode.E] = "Heal",
}

local Controller = {}

function Controller.bind(api: Types.Api, castEvent: RemoteEvent, stateEvent: RemoteEvent)
    local function trigger(id: Cooldown.AbilityId)
        local now = os.clock()
        if not Cooldown.canCast(api.tracker, id, now) then
            return
        end
        Cooldown.recordCast(api.tracker, id, now)
        castEvent:FireServer(id)
    end

    for id, slot in pairs(api.slots) do
        table.insert(
            api.connections,
            slot.button.Activated:Connect(function()
                trigger(id)
            end)
        )
    end

    table.insert(
        api.connections,
        UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
            if gameProcessed then
                return
            end
            local abilityId = KEYBINDS[input.KeyCode]
            if abilityId then
                trigger(abilityId)
            end
        end)
    )

    table.insert(
        api.connections,
        stateEvent.OnClientEvent:Connect(function(payload: any)
            if type(payload) ~= "table" or not Cooldown.isValid(payload.id) then
                return
            end
            local id = payload.id :: Cooldown.AbilityId
            local cd = if type(payload.cooldown) == "number" then payload.cooldown else Cooldown.duration(id)
            api.tracker.readyAt[id] = os.clock() + cd
        end)
    )

    table.insert(
        api.connections,
        RunService.RenderStepped:Connect(function()
            if not api.running then
                return
            end
            Overlay.updateSlots(api.slots, api.tracker, os.clock())
        end)
    )
end

return Controller
