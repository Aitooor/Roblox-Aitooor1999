--!strict
-- Pure emote catalog, default ownership, unlock validation, and snapshots.

local CatalogData = require("./CatalogData")

local Catalog = {}

export type Emote = {
    Id: string,
    Title: string,
    Category: string,
    Icon: string,
    Accent: { number },
    Cost: number,
    Duration: number,
    Loop: boolean,
}

Catalog.DEFAULT_CATALOG = CatalogData :: { Emote }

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

function Catalog.defaultOwned(catalog: { Emote }): { [string]: boolean }
    local owned: { [string]: boolean } = {}
    for _, emote in ipairs(catalog) do
        if emote.Cost <= 0 then
            owned[emote.Id] = true
        end
    end
    return owned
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

function Catalog.snapshot(
    catalog: { Emote },
    owned: { [string]: boolean },
    wheel: { [number]: string }?,
    activeId: string?
): { any }
    local slotById: { [string]: number } = {}
    if wheel then
        for slot, id in pairs(wheel) do
            if type(id) == "string" then
                slotById[id] = slot
            end
        end
    end
    local rows: { any } = {}
    for _, emote in ipairs(catalog) do
        table.insert(rows, {
            Id = emote.Id,
            Title = emote.Title,
            Category = emote.Category,
            Icon = emote.Icon,
            Accent = emote.Accent,
            Cost = emote.Cost,
            Duration = emote.Duration,
            Loop = emote.Loop,
            Owned = owned[emote.Id] == true,
            Slot = slotById[emote.Id],
            Active = activeId == emote.Id,
        })
    end
    return rows
end

return Catalog
