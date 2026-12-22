--!strict
return function(redraw: () -> ())
    local timer: thread? = nil
    return function(tab: string, state: any)
        if timer then
            task.cancel(timer)
            timer = nil
        end
        if tab ~= "wheel" or (state.freeSpins or 0) > 0 then
            return
        end
        local left = (state.nextFreeSpin or 0) - workspace:GetServerTimeNow()
        if left > 0 then
            timer = task.delay(math.min(left, 15), function()
                timer = nil
                redraw()
            end)
        end
    end
end
