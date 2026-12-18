--!strict
-- Pure audio catalogue types shared across Mix submodules.

export type Sound = {
    SoundId: string,
    Volume: number,
    Pitch: number,
    Looped: boolean,
}

export type Hook = {
    Capability: string,
    Signal: string,
    Sfx: string,
}

export type Spec = {
    Ambient: Sound?,
    Sfx: { [string]: Sound },
    Hooks: { Hook },
}

return {}
