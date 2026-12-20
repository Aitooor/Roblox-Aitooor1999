--!strict
-- Shared types for non-repeating survival game sessions.

export type PlayerState = {
    userId: number,
    name: string,
    alive: boolean,
    roundsSurvived: number,
    score: number,
    eliminatedRound: number?,
}

export type MatchState = {
    allGames: { string },
    usedGames: { [string]: boolean },
    currentGame: string?,
    round: number,
    targetRounds: number,
    initialCount: number,
    players: { [number]: PlayerState },
}

return {}
