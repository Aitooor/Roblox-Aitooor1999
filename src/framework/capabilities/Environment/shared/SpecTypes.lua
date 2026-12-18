--!strict
-- Pure lighting spec types: palette and full environment spec.

export type Palette = {
    ClockTime: number,
    Ambient: { number },
    Atmosphere: { number },
    Density: number,
}

export type Spec = {
    DayLengthSeconds: number,
    Day: Palette,
    Night: Palette,
    Bloom: number,
    Correction: { Brightness: number, Contrast: number, Saturation: number },
}

return {}
