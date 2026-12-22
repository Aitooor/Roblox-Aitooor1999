--!strict
-- Use one cinematic for inventory, pedestal and nest hatches.

return function(gui: ScreenGui, event: RemoteEvent)
    local cinematic = require(script.Parent.HatchCinematic3D)
    local autoHatch = require(script.Parent.AutoHatch)
    event.OnClientEvent:Connect(function(items)
        if type(items) == "table" and #items > 0 then
            local overlay = cinematic.play(gui, items)
            if overlay then
                autoHatch.reveal(overlay)
            end
        end
    end)
end
