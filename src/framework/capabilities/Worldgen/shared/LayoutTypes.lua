--!strict
-- Shared data types for pure world layout planning.

local LayoutTypes = {}

export type Helpers = {
    hash: (seed: number, a: number, b: number) -> number,
    rng: (seed: number) -> () -> number,
    key: (cx: number, cz: number) -> string,
}

export type Platform = {
    X: number,
    Y: number,
    Z: number,
    Radius: number,
    Height: number,
    Trees: number,
}

export type ChunkPlan = {
    Key: string,
    X: number,
    Z: number,
    Seed: number,
    Platforms: { Platform },
    Spawn: { X: number, Y: number, Z: number }?,
}

export type Area = {
    Seed: number,
    Spawn: { X: number, Y: number, Z: number },
    Central: { Radius: number, Height: number },
    Islands: { Platform },
}

export type Mode = "Infinite" | "Bounded"

return LayoutTypes
