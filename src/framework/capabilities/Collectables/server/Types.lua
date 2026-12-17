--!strict
-- Shared shapes of the Collectables server capability.

export type Record = {
    part: BasePart,
    prompt: ProximityPrompt,
    base: Vector3,
    phase: number,
    value: number,
    active: boolean,
}

export type Env = {
    items: { Record },
    economy: any,
    progress: any,
    collected: any,
    respawnSeconds: number,
}

return {}
