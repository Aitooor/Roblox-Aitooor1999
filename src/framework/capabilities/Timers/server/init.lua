--!strict
-- Timers (server): one ticking clock, on the server's own time. It is the only place a
-- clock is counted, so two systems never disagree about how long a round is.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Countdown = require(ReplicatedStorage.Framework.Capabilities.Timers.Countdown)
local Signal = require(ReplicatedStorage.Framework.Core.Signal)

local Timers = { Id = "Timers" }

local TICK_SECONDS = 0.25

function Timers.Init(ctx: any): any
    local expired = Signal.new()
    local state: Countdown.State = { Remaining = 0, Running = false }
    local log = ctx.Logger

    return {
        expired = expired,
        running = true,
        report = function(message: string)
            if log then
                log:error(message)
            end
        end,
        start = function(seconds: number)
            state = Countdown.start(seconds)
        end,
        stop = function()
            state = { Remaining = state.Remaining, Running = false }
        end,
        remaining = function(): number
            return state.Remaining
        end,
        isRunning = function(): boolean
            return state.Running
        end,
        -- The loop is the only writer; everything else reads `state()`.
        state = function(): Countdown.State
            return state
        end,
        set = function(next: Countdown.State)
            state = next
        end,
    }
end

function Timers.Start(_ctx: any, api: any)
    task.spawn(function()
        while api.running do
            task.wait(TICK_SECONDS)
            local next, reachedZero = Countdown.tick(api.state(), TICK_SECONDS)
            api.set(next)
            if reachedZero then
                -- A handler that throws must not kill the only ticker: the next round
                -- would never end.
                local ok, err = pcall(function()
                    api.expired:fire()
                end)
                if not ok then
                    api.report(`a timer handler failed: {err}`)
                end
            end
        end
    end)
end

function Timers.Destroy(_ctx: any, api: any)
    api.running = false
    api.stop()
end

return Timers
