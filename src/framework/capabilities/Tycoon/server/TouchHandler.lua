--!strict
-- Handles debounced pad touch events and per-player debounce cleanup.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blueprint = require(ReplicatedStorage.Framework.Capability.Tycoon.Blueprint)

local TouchHandler = {}

export type Handler = {
    bindPad: (part: Part, pad: Blueprint.Pad, onTouch: (Player, Blueprint.Pad) -> boolean) -> (),
}

function TouchHandler.new(): Handler
    local debounce: { [Player]: { [string]: boolean } } = {}

    Players.PlayerRemoving:Connect(function(player: Player)
        debounce[player] = nil
    end)

    local function bindPad(part: Part, pad: Blueprint.Pad, onTouch: (Player, Blueprint.Pad) -> boolean)
        part.Touched:Connect(function(hit: BasePart)
            local character = hit.Parent
            local player = if character then Players:GetPlayerFromCharacter(character) else nil
            if not player then
                return
            end
            debounce[player] = debounce[player] or {}
            if debounce[player][pad.Id] then
                return
            end
            debounce[player][pad.Id] = true
            onTouch(player, pad)
            task.delay(0.5, function()
                if debounce[player] then
                    debounce[player][pad.Id] = nil
                end
            end)
        end)
    end

    return {
        bindPad = bindPad,
    }
end

return TouchHandler
