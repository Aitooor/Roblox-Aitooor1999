--!strict
-- Shared type definitions. Require this module to reference the exported types.

export type PlayerData = {
    coins: number,
    orbs: number,
}

export type Service = {
    Init: (self: any) -> (),
    Start: ((self: any) -> ())?,
}

return {}
