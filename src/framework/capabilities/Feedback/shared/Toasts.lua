--!strict
-- Pure toast queue: bounded, newest first, expires over time. No Roblox API.

local Toasts = {}
Toasts.__index = Toasts

export type Options = {
    capacity: number,
    ttl: number,
}

export type Toast = {
    id: number,
    text: string,
    remaining: number,
}

export type Toasts = typeof(setmetatable(
    {} :: { capacity: number, ttl: number, nextId: number, items: { Toast } },
    Toasts
))

function Toasts.new(options: Options): Toasts
    if options.capacity < 1 then
        error("toast capacity must be at least 1", 2)
    end
    if options.ttl <= 0 then
        error("toast ttl must be positive", 2)
    end
    return setmetatable({
        capacity = options.capacity,
        ttl = options.ttl,
        nextId = 1,
        items = {},
    }, Toasts)
end

-- Adds a toast and returns its id. The oldest toast is dropped when full.
function Toasts.push(self: Toasts, text: string): number
    local toast: Toast = { id = self.nextId, text = text, remaining = self.ttl }
    self.nextId += 1
    table.insert(self.items, toast)
    while #self.items > self.capacity do
        table.remove(self.items, 1)
    end
    return toast.id
end

-- Advances time. Non-positive values expire nothing.
function Toasts.tick(self: Toasts, seconds: number)
    if seconds <= 0 then
        return
    end
    local alive: { Toast } = {}
    for _, toast in ipairs(self.items) do
        toast.remaining -= seconds
        if toast.remaining > 0 then
            table.insert(alive, toast)
        end
    end
    self.items = alive
end

-- Live toasts, newest first.
function Toasts.active(self: Toasts): { Toast }
    local result: { Toast } = {}
    for index = #self.items, 1, -1 do
        table.insert(result, self.items[index])
    end
    return result
end

return Toasts
