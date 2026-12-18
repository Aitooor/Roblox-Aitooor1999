--!strict
-- Lumen 0.8.4 item catalog and equipment/socket bonus extractor.

export type Item = {
    Name: string,
    Slot: number,
    Sockets: number,
    Stat: string?,
    Amount: number,
    Kind: string,
}

local Items = {}

Items.LIST = {
    { Name = "Espada de alba", Slot = 1, Sockets = 2, Stat = "ATK", Amount = 5, Kind = "sword" },
    { Name = "Escudo de haya", Slot = 2, Sockets = 1, Stat = "DEF", Amount = 1, Kind = "shield" },
    { Name = "Yelmo del faro", Slot = 3, Sockets = 1, Stat = "DEF", Amount = 1, Kind = "helm" },
    { Name = "Anteojos", Slot = 4, Sockets = 1, Stat = nil, Amount = 0, Kind = "eyes" },
    { Name = "Pañuelo coral", Slot = 5, Sockets = 0, Stat = nil, Amount = 0, Kind = "scarf" },
    { Name = "Cota de viaje", Slot = 6, Sockets = 1, Stat = "DEF", Amount = 2, Kind = "armor" },
    { Name = "Capa del valle", Slot = 7, Sockets = 1, Stat = "DEF", Amount = 1, Kind = "cloak" },
    { Name = "Botas de cuero", Slot = 8, Sockets = 1, Stat = "DEF", Amount = 1, Kind = "boots" },
    { Name = "Anillo de sol", Slot = 9, Sockets = 1, Stat = "STR", Amount = 1, Kind = "ring" },
    { Name = "Anillo de luna", Slot = 9, Sockets = 1, Stat = "INT", Amount = 1, Kind = "ring" },
    { Name = "Lazo de sien", Slot = 4, Sockets = 0, Stat = nil, Amount = 0, Kind = "bowtie" },
    { Name = "Arco de fresno", Slot = 1, Sockets = 2, Stat = "ATK", Amount = 6, Kind = "bow" },
    { Name = "Vara de nácar", Slot = 1, Sockets = 2, Stat = "MATK", Amount = 7, Kind = "staff" },
    { Name = "Daga de brisa", Slot = 1, Sockets = 2, Stat = "ATK", Amount = 5, Kind = "dagger" },
    { Name = "Hacha de cobre", Slot = 1, Sockets = 2, Stat = "ATK", Amount = 7, Kind = "axe" },
    { Name = "Maza del alba", Slot = 1, Sockets = 2, Stat = "ATK", Amount = 5, Kind = "mace" },
    { Name = "Cota de bronce", Slot = 6, Sockets = 1, Stat = "DEF", Amount = 4, Kind = "armor" },
    { Name = "Botas aladas", Slot = 8, Sockets = 1, Stat = "DEF", Amount = 2, Kind = "boots" },
    { Name = "Lentes de sol", Slot = 4, Sockets = 1, Stat = "INT", Amount = 1, Kind = "eyes" },
    { Name = "Capa de ámbar", Slot = 7, Sockets = 1, Stat = "DEF", Amount = 3, Kind = "cloak" },
    { Name = "Escudo de ónix", Slot = 2, Sockets = 1, Stat = "DEF", Amount = 4, Kind = "shield" },
    { Name = "Sello del eco", Slot = 9, Sockets = 1, Stat = "VIT", Amount = 1, Kind = "ring" },
    { Name = "Mandoble de ónix", Slot = 1, Sockets = 1, Stat = "ATK", Amount = 14, Kind = "great" },
    { Name = "Daga de ámbar", Slot = 1, Sockets = 0, Stat = "ATK", Amount = 11, Kind = "fang" },
    { Name = "Báculo del eco", Slot = 1, Sockets = 2, Stat = "MATK", Amount = 13, Kind = "oracle" },
    { Name = "Hebilla de seda", Slot = 9, Sockets = 0, Stat = "DEX", Amount = 1, Kind = "pin" },
    { Name = "Cinta del brote", Slot = 4, Sockets = 0, Stat = "INT", Amount = 1, Kind = "ribbon" },
    { Name = "Broquel de cobre", Slot = 2, Sockets = 0, Stat = "DEF", Amount = 3, Kind = "buckler" },
    { Name = "Arco del alba", Slot = 1, Sockets = 1, Stat = "ATK", Amount = 12, Kind = "dawn" },
    { Name = "Túnica del soto", Slot = 6, Sockets = 1, Stat = "DEF", Amount = 2, Kind = "robe" },
    { Name = "Manto de Shion", Slot = 7, Sockets = 1, Stat = "DEF", Amount = 4, Kind = "cloak" },
} :: { Item }

Items.BONUS_STAT = { [18] = "AGI", [20] = "AGI", [21] = "VIT", [30] = "INT", [31] = "INT" }

function Items.bonusesOf(
    eq: { number },
    sockets: { [string]: { number } }?,
    cards: { any }
): { { Stat: string, Amount: number } }
    local out: { { Stat: string, Amount: number } } = {}
    for _, id in ipairs(eq) do
        local item = Items.LIST[id]
        if item then
            if item.Stat and item.Amount ~= 0 then
                table.insert(out, { Stat = item.Stat, Amount = item.Amount })
            end
            local extraStat = Items.BONUS_STAT[id]
            if extraStat then
                table.insert(out, { Stat = extraStat, Amount = 1 })
            end
            local list = if sockets then sockets[tostring(id)] else nil
            if list then
                for _, cid in ipairs(list) do
                    local card = cards[cid]
                    if card then
                        table.insert(out, { Stat = card.Stat, Amount = card.Amount })
                    end
                end
            end
        end
    end
    return out
end

return Items
