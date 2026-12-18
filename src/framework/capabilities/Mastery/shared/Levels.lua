--!strict
-- Pure Mastery state container: tracks, progress, milestones, and serialization.

local LevelMath = require("./LevelMath")
local LevelTypes = require("./LevelTypes")
local TrackDef = require("./TrackDef")

local Levels = {}

function Levels.new(initialTracks: { any }?): any
    local tracks: { [string]: LevelTypes.TrackDef } = {}
    local order: { string } = {}
    local progress: { [string]: { Level: number, Xp: number } } = {}

    local function ensure(id: string): { Level: number, Xp: number }
        if not progress[id] then
            progress[id] = { Level = 1, Xp = 0 }
        end
        return progress[id]
    end

    local function registerTrack(def: any): LevelTypes.TrackDef
        local norm = TrackDef.normalise(def)
        if not tracks[norm.Id] then
            table.insert(order, norm.Id)
        end
        tracks[norm.Id] = norm
        ensure(norm.Id)
        return norm
    end

    for _, def in ipairs(if type(initialTracks) == "table" then initialTracks else {}) do
        registerTrack(def)
    end

    local function snapshot(): { LevelTypes.SnapshotRow }
        local rows: { LevelTypes.SnapshotRow } = {}
        for _, id in ipairs(order) do
            table.insert(rows, LevelMath.snapshotRow(tracks[id], ensure(id)))
        end
        return rows
    end

    return {
        registerTrack = registerTrack,
        getTrack = function(id: string)
            return tracks[id]
        end,
        getProgress = function(id: string): LevelTypes.TrackProgress
            local e, t = ensure(id), tracks[id]
            return {
                TrackId = id,
                Level = e.Level,
                Xp = e.Xp,
                NextXp = if t then LevelMath.xpForLevel(t, e.Level) else 0,
            }
        end,
        addXp = function(id: string, amount: number): LevelTypes.GainResult
            local t = tracks[id] or registerTrack({ Id = id })
            local e = ensure(id)
            local res = LevelMath.applyXp(t, e.Level, e.Xp, amount)
            e.Level, e.Xp = res.Level, res.Xp
            return res
        end,
        unlockedMilestones = function(id: string)
            local t = tracks[id]
            return if t then LevelMath.unlockedMilestones(t, ensure(id).Level) else {}
        end,
        snapshot = snapshot,
        serialize = function()
            local out: { [string]: { Level: number, Xp: number } } = {}
            for id, e in pairs(progress) do
                out[id] = { Level = e.Level, Xp = e.Xp }
            end
            return out
        end,
        hydrate = function(raw: { [string]: { Level: number, Xp: number } }?)
            if type(raw) ~= "table" then
                return
            end
            for id, e in pairs(raw) do
                if type(id) == "string" and type(e) == "table" then
                    progress[id] = {
                        Level = math.max(1, math.floor(tonumber(e.Level) or 1)),
                        Xp = math.max(0, math.floor(tonumber(e.Xp) or 0)),
                    }
                end
            end
        end,
    }
end

return Levels
