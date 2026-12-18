--!strict
-- Pure math helpers for Mastery XP curves, level-ups, and milestone unlocks.

local LevelTypes = require("./LevelTypes")

local LevelMath = {}

function LevelMath.xpForLevel(track: LevelTypes.TrackDef, level: number): number
    local clamped = math.max(1, math.floor(level))
    if clamped >= track.MaxLevel then
        return 0
    end
    return math.max(1, math.floor(track.BaseXp * (track.Growth ^ (clamped - 1)) + 0.5))
end

function LevelMath.unlockedMilestones(track: LevelTypes.TrackDef, level: number): { LevelTypes.MilestoneDef }
    local out: { LevelTypes.MilestoneDef } = {}
    for _, m in ipairs(track.Milestones) do
        if level >= m.Level then
            table.insert(out, m)
        end
    end
    return out
end

function LevelMath.applyXp(
    track: LevelTypes.TrackDef,
    startLevel: number,
    startXp: number,
    gain: number
): LevelTypes.GainResult
    local level = math.clamp(math.floor(startLevel), 1, track.MaxLevel)
    local xp = if level >= track.MaxLevel then 0 else math.max(0, math.floor(startXp)) + math.max(0, math.floor(gain))
    local prevLevel = level

    while level < track.MaxLevel do
        local needed = LevelMath.xpForLevel(track, level)
        if needed <= 0 or xp < needed then
            break
        end
        xp -= needed
        level += 1
    end
    if level >= track.MaxLevel then
        xp = 0
    end

    local unlocked: { LevelTypes.MilestoneDef } = {}
    for _, m in ipairs(track.Milestones) do
        if m.Level > prevLevel and m.Level <= level then
            table.insert(unlocked, m)
        end
    end

    return {
        TrackId = track.Id,
        Level = level,
        Xp = xp,
        NextXp = LevelMath.xpForLevel(track, level),
        LeveledUp = level > prevLevel,
        LevelsGained = level - prevLevel,
        Unlocked = unlocked,
    }
end

function LevelMath.snapshotRow(t: LevelTypes.TrackDef, e: { Level: number, Xp: number }): LevelTypes.SnapshotRow
    return {
        Id = t.Id,
        Label = t.Label,
        Level = e.Level,
        MaxLevel = t.MaxLevel,
        Xp = e.Xp,
        NextXp = LevelMath.xpForLevel(t, e.Level),
        UnlockedCount = #LevelMath.unlockedMilestones(t, e.Level),
        TotalMilestones = #t.Milestones,
    }
end

return LevelMath
