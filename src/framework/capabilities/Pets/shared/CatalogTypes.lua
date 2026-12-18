--!strict
-- Shared type definitions for pet catalog entries and UI state rows.

export type Pet = {
    Id: string,
    Name: string,
    Price: number,
    Color: { number },
    EyeColor: { number },
    Size: number,
}

export type Row = {
    Id: string,
    Name: string,
    Price: number,
    Owned: boolean,
    Equipped: boolean,
}

return {}
