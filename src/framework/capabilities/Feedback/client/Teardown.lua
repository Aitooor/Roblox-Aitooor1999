--!strict
-- Tears the HUD down and stops the refresh loop. Safe to call when nothing is up.

local Store = require(script.Parent.Store)

return function()
    local current = Store.get()
    if not current then
        return
    end
    current.running = false
    for _, conn in ipairs(current.charConnections) do
        conn:Disconnect()
    end
    current.charConnections = {}
    for _, conn in ipairs(current.connections) do
        conn:Disconnect()
    end
    current.connections = {}
    if current.hpTween then
        current.hpTween:Cancel()
        current.hpTween = nil
    end
    for _, label in pairs(current.rendered) do
        label:Destroy()
    end
    current.rendered = {}
    current.gui:Destroy()
    Store.set(nil)
end
