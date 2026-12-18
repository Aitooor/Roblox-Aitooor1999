--!strict
-- Shared type definitions for ActionCamera's pure camera specification.

export type CameraMode =
    "TopDown"
    | "Isometric"
    | "ThirdPerson"
    | "OverShoulder"
    | "ThirdPersonWide"
    | "FirstPerson"
    | "FirstPersonBob"

export type Preset = {
    Height: number,
    BackOffset: number,
    SideOffset: number,
    Fov: number,
    MinZoom: number,
    MaxZoom: number,
    BobIntensity: number,
    ShowAimRing: boolean,
}

export type Spec = {
    Mode: CameraMode,
    Height: number,
    BackOffset: number,
    SideOffset: number,
    Fov: number,
    Smoothness: number,
    ShowAimRing: boolean,
    RingRadius: number,
    MinZoom: number,
    MaxZoom: number,
    BobIntensity: number,
    AllowSwitch: boolean,
    CycleModes: { CameraMode },
}

return {}
