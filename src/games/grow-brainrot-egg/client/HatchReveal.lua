--!strict
-- Use one cinematic for inventory, pedestal and nest hatches.

return function(gui: ScreenGui, event: RemoteEvent)
    local cinematic = require(script.Parent.HatchCinematic3D)
    event.OnClientEvent:Connect(function(items)
        if type(items) == "table" and #items > 0 then
            cinematic.play(gui, items)
        end
    end)
end
