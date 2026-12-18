--!strict
-- Lumen 0.8.4 card catalog (post-patch 0.8.4 values).

export type Card = {
    Name: string,
    Slot: number,
    Stat: string,
    Amount: number,
    SlotLabel: string,
}

local Cards: { Card } = {
    { Name = "Menta", Slot = 1, Stat = "STR", Amount = 1, SlotLabel = "Arma" },
    { Name = "Roble", Slot = 6, Stat = "VIT", Amount = 1, SlotLabel = "Armadura" },
    { Name = "Vigía", Slot = 4, Stat = "INT", Amount = 2, SlotLabel = "Anteojos" },
    { Name = "Ámbar", Slot = 9, Stat = "DEX", Amount = 1, SlotLabel = "Accesorio" },
    { Name = "Céfiro", Slot = 7, Stat = "AGI", Amount = 1, SlotLabel = "Capa" },
    { Name = "Marea", Slot = 2, Stat = "VIT", Amount = 1, SlotLabel = "Escudo" },
    { Name = "Aurora", Slot = 3, Stat = "INT", Amount = 2, SlotLabel = "Casco" },
    { Name = "Trébol", Slot = 8, Stat = "LUK", Amount = 1, SlotLabel = "Botas" },
    { Name = "Brasa", Slot = 1, Stat = "MATK", Amount = 1, SlotLabel = "Arma" },
    { Name = "Micelio", Slot = 7, Stat = "INT", Amount = 1, SlotLabel = "Capa" },
    { Name = "Santuario", Slot = 8, Stat = "DEX", Amount = 1, SlotLabel = "Botas" },
    { Name = "Sal", Slot = 2, Stat = "DEF", Amount = 1, SlotLabel = "Escudo" },
    { Name = "Vigilia", Slot = 6, Stat = "VIT", Amount = 1, SlotLabel = "Armadura" },
    { Name = "Vigía", Slot = 1, Stat = "DEX", Amount = 1, SlotLabel = "Arma" },
    { Name = "Acero", Slot = 1, Stat = "STR", Amount = 1, SlotLabel = "Arma" },
    { Name = "Silencio", Slot = 4, Stat = "INT", Amount = 1, SlotLabel = "Cabeza media" },
    { Name = "Sal negra", Slot = 7, Stat = "AGI", Amount = 1, SlotLabel = "Capa" },
}

return Cards
