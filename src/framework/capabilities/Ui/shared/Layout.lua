--!strict
-- Pure sizing rules for responsive game interfaces.
local Layout = {}

function Layout.scale(width: number, height: number): number
    if width <= 0 or height <= 0 then
        return 1
    end
    return math.clamp(math.min(width / 760, height / 430), 0.45, 1.15)
end

function Layout.columns(width: number, cell: number, gap: number): number
    if cell <= 0 or gap < 0 then
        return 1
    end
    return math.max(1, math.floor((width + gap) / (cell + gap)))
end

return Layout
