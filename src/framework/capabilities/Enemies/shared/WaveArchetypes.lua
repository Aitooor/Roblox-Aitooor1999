--!strict
-- Enemy archetype selection and per-spawn stat scaling.

local WaveTypes = require("./WaveTypes")

export type Archetype = WaveTypes.Archetype
export type EnemySpawn = WaveTypes.EnemySpawn

local WaveArchetypes = {}

function WaveArchetypes.archetypeFor(waveNumber: number, index: number): Archetype
    if waveNumber % 5 == 0 and index == 1 then
        return "Boss"
    end
    if waveNumber >= 3 and index % 4 == 0 then
        return "Brute"
    end
    if waveNumber >= 2 and index % 3 == 0 then
        return "Ranged"
    end
    return "Chaser"
end

function WaveArchetypes.buildSpawn(
    archetype: Archetype,
    angle: number,
    baseHp: number,
    baseSpeed: number,
    baseReward: number
): EnemySpawn
    if archetype == "Boss" then
        return {
            archetype = "Boss",
            angle = angle,
            hp = math.max(1, math.round(baseHp * 5)),
            speed = math.max(4, baseSpeed * 0.8),
            reward = baseReward * 5,
            sizeScale = 1.9,
            ranged = false,
        }
    end
    if archetype == "Brute" then
        return {
            archetype = "Brute",
            angle = angle,
            hp = math.max(1, math.round(baseHp * 2.2)),
            speed = math.max(4, baseSpeed * 0.75),
            reward = math.round(baseReward * 2),
            sizeScale = 1.4,
            ranged = false,
        }
    end
    if archetype == "Ranged" then
        return {
            archetype = "Ranged",
            angle = angle,
            hp = math.max(1, math.round(baseHp * 0.8)),
            speed = baseSpeed * 0.9,
            reward = math.round(baseReward * 1.25),
            sizeScale = 0.95,
            ranged = true,
        }
    end
    return {
        archetype = "Chaser",
        angle = angle,
        hp = baseHp,
        speed = baseSpeed,
        reward = baseReward,
        sizeScale = 1,
        ranged = false,
    }
end

return WaveArchetypes
