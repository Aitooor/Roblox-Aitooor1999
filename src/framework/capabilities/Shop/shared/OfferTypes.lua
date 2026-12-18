--!strict
-- Shared type definitions for shop offers and catalogues.

export type Offer = {
    Id: string,
    Name: string,
    Effect: string,
    PerLevel: number,
    BaseCost: number,
    Growth: number,
    MaxLevel: number,
}

export type Catalog = { [string]: Offer }

return {}
