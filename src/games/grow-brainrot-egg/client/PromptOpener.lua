--!strict
-- Listens to 3D station ProximityPrompts carrying the "OpenTab" attribute.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")

local PromptOpener = {}

function PromptOpener.start(onOpen: (string) -> ())
    ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, player: Player)
        if player ~= Players.LocalPlayer then
            return
        end
        local tab = prompt:GetAttribute("OpenTab")
        if type(tab) == "string" and tab ~= "" then
            onOpen(tab)
        end
    end)
end

return PromptOpener
