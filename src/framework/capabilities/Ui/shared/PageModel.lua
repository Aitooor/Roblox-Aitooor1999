--!strict
-- Pure pagination rules shared by fixed-size menus.
local Pages = {}

function Pages.count(items: number, capacity: number): number
    return math.max(1, math.ceil(math.max(0, items) / math.max(1, math.floor(capacity))))
end

function Pages.clamp(page: number, items: number, capacity: number): number
    return math.clamp(math.floor(page), 1, Pages.count(items, capacity))
end

function Pages.range(page: number, items: number, capacity: number): (number, number)
    local size = math.max(1, math.floor(capacity))
    local current = Pages.clamp(page, items, size)
    return (current - 1) * size + 1, math.min(current * size, items)
end

return Pages
