--!strict
-- Refresh loop: ticks the toast queue and mirrors it into labels.

local Toast = require(script.Parent.Toast)
local Types = require(script.Parent.Types)

local REFRESH_SECONDS = 0.1

return function(current: Types.State)
    while current.running do
        local dt = task.wait(REFRESH_SECONDS)
        current.queue:tick(dt)

        local live: { [number]: boolean } = {}
        local liveList = current.queue:active()
        for index, toast in ipairs(liveList) do
            live[toast.id] = true
            local label = current.rendered[toast.id]
            if not label then
                label = Toast(current.stack, toast.text, index, current.theme)
                current.rendered[toast.id] = label
            end
            -- Newest first: keep the order in step with the queue.
            label.LayoutOrder = index
        end
        for id, label in pairs(current.rendered) do
            if not live[id] then
                label:Destroy()
                current.rendered[id] = nil
            end
        end
    end
end
