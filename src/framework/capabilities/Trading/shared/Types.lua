--!strict
-- Pure data types for 2-player coin trade sessions.

export type Status = "open" | "executed" | "cancelled"

export type State = {
    Id: string,
    PlayerA: any,
    PlayerB: any,
    OfferA: number,
    OfferB: number,
    ConfirmedA: boolean,
    ConfirmedB: boolean,
    Status: Status,
}

export type ExecuteResult = {
    Ok: boolean,
    Reason: string?,
    DeltaA: number,
    DeltaB: number,
}

return {}
