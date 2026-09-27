--!strict
-- Pure internal event bus (no Roblox API).

local Signal = {}
Signal.__index = Signal

export type Handler = (...any) -> ()

export type Connection = {
    Disconnect: (self: Connection) -> (),
}

export type Signal = typeof(setmetatable({} :: { handlers: { Handler } }, Signal))

function Signal.new(): Signal
    return setmetatable({ handlers = {} }, Signal)
end

function Signal.connect(self: Signal, handler: Handler): Connection
    table.insert(self.handlers, handler)
    return {
        Disconnect = function()
            local index = table.find(self.handlers, handler)
            if index then
                table.remove(self.handlers, index)
            end
        end,
    }
end

function Signal.fire(self: Signal, ...: any)
    -- Iterate a copy so handlers may connect/disconnect while firing.
    local snapshot = table.clone(self.handlers)
    for _, handler in snapshot do
        handler(...)
    end
end

return Signal
