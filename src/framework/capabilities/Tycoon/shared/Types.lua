--!strict
-- Shared shapes of the tycoon blueprint.

export type Pad = {
    Id: string,
    Name: string,
    Cost: number,
    Depends: { string },
    IncomePerSec: number,
    Position: { number },
    Color: { number },
}

return {}
