--!strict
-- Thin wrapper delegating egg hatch reveals to the 3D ViewportFrame cinematic.

return function(gui: ScreenGui, event: RemoteEvent)
    local cinematic = require(script.Parent.HatchCinematic3D)
    event.OnClientEvent:Connect(function(items)
        if type(items) == "table" and #items > 0 then
            cinematic.play(gui, items)
        end
    end)
end
