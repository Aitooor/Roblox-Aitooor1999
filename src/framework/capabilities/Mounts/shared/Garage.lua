--!strict
-- Pure mount catalog and unlock validation.

local Garage = {}

export type Mount = {
    Id: string,
    Title: string,
    Cost: number,
    SpeedBonus: number,
    JumpBonus: number,
    Color: { number },
}

Garage.DEFAULT_CATALOG = {
    { Id = "Hoverboard", Title = "Hoverboard", Cost = 100, SpeedBonus = 10, JumpBonus = 10, Color = { 60, 200, 255 } },
    { Id = "TurboBoard", Title = "Turbo Board", Cost = 250, SpeedBonus = 18, JumpBonus = 16, Color = { 255, 130, 50 } },
    {
        Id = "StarGlider",
        Title = "Star Glider",
        Cost = 500,
        SpeedBonus = 26,
        JumpBonus = 28,
        Color = { 200, 110, 255 },
    },
} :: { Mount }

function Garage.catalog(config: any): { Mount }
    if type(config) == "table" and type(config.Mounts) == "table" and type(config.Mounts.Catalog) == "table" then
        return config.Mounts.Catalog :: { Mount }
    end
    return Garage.DEFAULT_CATALOG
end

function Garage.getMount(catalog: { Mount }, id: string): Mount?
    for _, mount in ipairs(catalog) do
        if mount.Id == id then
            return mount
        end
    end
    return nil
end

function Garage.canUnlock(owned: { [string]: boolean }, coins: number, mount: Mount): (boolean, string?)
    if owned[mount.Id] == true then
        return false, "already owned"
    end
    if coins < mount.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

function Garage.snapshot(catalog: { Mount }, owned: { [string]: boolean }, equippedId: string?): { any }
    local rows: { any } = {}
    for _, mount in ipairs(catalog) do
        table.insert(rows, {
            Id = mount.Id,
            Title = mount.Title,
            Cost = mount.Cost,
            SpeedBonus = mount.SpeedBonus,
            JumpBonus = mount.JumpBonus,
            Owned = owned[mount.Id] == true,
            Equipped = equippedId == mount.Id,
        })
    end
    return rows
end

return Garage
