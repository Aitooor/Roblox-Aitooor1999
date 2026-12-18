--!strict
-- Shared shapes of the obby course.

export type Platform = {
    Id: string,
    Position: { number },
    Size: { number },
    Color: { number },
}

export type Killbrick = {
    Id: string,
    Position: { number },
    Size: { number },
}

export type JumpPad = {
    Id: string,
    Position: { number },
    Size: { number },
    BoostVelocity: number,
}

export type Checkpoint = {
    Index: number,
    Position: { number },
    Size: { number },
    Reward: number,
    IsFinish: boolean,
}

export type CourseData = {
    Platforms: { Platform },
    Killbricks: { Killbrick },
    JumpPads: { JumpPad },
    Checkpoints: { Checkpoint },
}

return {}
