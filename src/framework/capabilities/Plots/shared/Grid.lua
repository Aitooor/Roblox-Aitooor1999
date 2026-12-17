--!strict
-- Pure plot prop catalog, grid slot layout, and placement validation.

local Grid = {}

export type Prop = {
    Id: string,
    Title: string,
    Cost: number,
    Size: { number },
    Color: { number },
}

Grid.MAX_PROPS = 9

local DEFAULT_PROPS: { Prop } = {
    { Id = "Lamp", Title = "Street Lamp", Cost = 40, Size = { 1.5, 6, 1.5 }, Color = { 255, 225, 130 } },
    { Id = "Fountain", Title = "Fountain", Cost = 120, Size = { 5, 3, 5 }, Color = { 90, 190, 255 } },
    { Id = "Statue", Title = "Hero Statue", Cost = 200, Size = { 3, 7, 3 }, Color = { 215, 200, 150 } },
    { Id = "GardenBed", Title = "Garden Bed", Cost = 80, Size = { 5, 1.2, 3.5 }, Color = { 95, 200, 105 } },
}

function Grid.defaultProps(): { Prop }
    return DEFAULT_PROPS
end

function Grid.getProp(props: { Prop }, id: string): Prop?
    for _, prop in ipairs(props) do
        if prop.Id == id then
            return prop
        end
    end
    return nil
end

function Grid.slotOffset(index: number): { number }
    local zero = math.max(0, index - 1)
    local col = zero % 3
    local row = math.floor(zero / 3)
    return { (col - 1) * 8, 0.5, (row - 1) * 8 }
end

function Grid.canPlace(placedCount: number, maxProps: number, coins: number, prop: Prop): (boolean, string?)
    if placedCount >= maxProps then
        return false, "plot is full"
    end
    if coins < prop.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

function Grid.snapshot(props: { Prop }, placedCount: number, maxProps: number): { any }
    local rows: { any } = {}
    local full = placedCount >= maxProps
    for _, prop in ipairs(props) do
        table.insert(rows, {
            Id = prop.Id,
            Title = prop.Title,
            Cost = prop.Cost,
            Full = full,
        })
    end
    return rows
end

return Grid
