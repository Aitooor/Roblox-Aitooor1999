--!strict
-- Pure emote catalog and unlock validation.

local Catalog = {}

export type Emote = {
    Id: string,
    Title: string,
    Cost: number,
    Duration: number,
}

Catalog.DEFAULT_CATALOG = {
    { Id = "Wave", Title = "Wave", Cost = 50, Duration = 1.2 },
    { Id = "Spin", Title = "Spin", Cost = 100, Duration = 1.0 },
    { Id = "JumpJoy", Title = "Jump Joy", Cost = 150, Duration = 1.1 },
    { Id = "VictoryPose", Title = "Victory Pose", Cost = 250, Duration = 1.5 },
} :: { Emote }

function Catalog.catalog(config: any): { Emote }
    if type(config) == "table" and type(config.Emotes) == "table" and type(config.Emotes.Catalog) == "table" then
        return config.Emotes.Catalog :: { Emote }
    end
    return Catalog.DEFAULT_CATALOG
end

function Catalog.getEmote(catalog: { Emote }, id: string): Emote?
    for _, emote in ipairs(catalog) do
        if emote.Id == id then
            return emote
        end
    end
    return nil
end

function Catalog.canUnlock(owned: { [string]: boolean }, coins: number, emote: Emote): (boolean, string?)
    if owned[emote.Id] == true then
        return false, "already owned"
    end
    if coins < emote.Cost then
        return false, "not enough coins"
    end
    return true, nil
end

function Catalog.snapshot(catalog: { Emote }, owned: { [string]: boolean }): { any }
    local rows: { any } = {}
    for _, emote in ipairs(catalog) do
        table.insert(rows, {
            Id = emote.Id,
            Title = emote.Title,
            Cost = emote.Cost,
            Duration = emote.Duration,
            Owned = owned[emote.Id] == true,
        })
    end
    return rows
end

return Catalog
