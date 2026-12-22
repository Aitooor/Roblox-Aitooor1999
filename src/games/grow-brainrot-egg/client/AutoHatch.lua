--!strict
local AutoHatch = {}
local generation = 0
local running = false
local waiting = false

function AutoHatch.active(): boolean
    return running
end

function AutoHatch.stop()
    generation += 1
    running, waiting = false, false
end

function AutoHatch.start(request: () -> (), hasMore: () -> boolean, refresh: (() -> ())?)
    generation += 1
    local token = generation
    running = true
    if refresh then
        refresh()
    end
    task.spawn(function()
        while token == generation and hasMore() do
            waiting = true
            request()
            local deadline = os.clock() + 10
            repeat
                task.wait(0.1)
            until token ~= generation or not waiting or os.clock() >= deadline
            if waiting then
                break
            end
            task.wait(0.25)
        end
        if token == generation then
            AutoHatch.stop()
            if refresh then
                refresh()
            end
        end
    end)
end

function AutoHatch.reveal(overlay: GuiObject)
    if not running or not waiting then
        return
    end
    local token = generation
    overlay.Destroying:Once(function()
        if token == generation then
            waiting = false
        end
    end)
end

return AutoHatch
