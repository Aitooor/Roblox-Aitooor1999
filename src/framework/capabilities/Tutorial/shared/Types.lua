--!strict
-- Shared types for 30-second onboarding steps and progression state.

export type Step = {
    Id: string,
    Title: string,
    Description: string,
}

export type Progress = {
    CurrentIndex: number,
    Total: number,
    Completed: boolean,
    Dismissed: boolean,
    Step: Step?,
}

return {}
