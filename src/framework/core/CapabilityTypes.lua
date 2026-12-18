--!strict
-- Shared contract types for capability composition, resolution, and boot.

-- What validate/order need: the composition facts.
export type Composition = {
    Id: string,
    Depends: { string }?,
    Priority: number?,
}

-- What a capability module returns in one realm (spec §5.1). A capability that
-- only has shared code contributes no behaviour in a realm, so Init is optional.
export type Part = {
    Id: string,
    Depends: { string }?,
    Priority: number?,
    Init: ((ctx: any) -> any)?,
    Start: ((ctx: any, api: any) -> ())?,
    Destroy: ((ctx: any, api: any) -> ())?,
}

-- Minimal shape of the logger a boot context may expose.
export type Reporter = {
    error: (self: Reporter, message: string) -> (),
}

-- Lookups used to resolve a capability in one realm.
export type Lookups = {
    shared: (id: string) -> any,
    realm: (id: string) -> any,
}

return {}
