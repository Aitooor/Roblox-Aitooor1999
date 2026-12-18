--!strict
-- Normalises Mastery track definitions and milestone lists.

local LevelTypes = require("./LevelTypes")

local TrackDef = {}

function TrackDef.normalise(raw: any): LevelTypes.TrackDef
    local id = if type(raw.Id) == "string" then raw.Id else "Default"
    local milestones: { LevelTypes.MilestoneDef } = {}
    if type(raw.Milestones) == "table" then
        for _, rawM in ipairs(raw.Milestones) do
            local m: any = rawM
            if type(m) == "table" and tonumber(m.Level) then
                local lvl = math.floor(tonumber(m.Level) :: number)
                table.insert(milestones, {
                    Level = lvl,
                    Id = tostring(m.Id or ("M" .. tostring(lvl))),
                    Label = tostring(m.Label or ("Level " .. tostring(lvl))),
                })
            end
        end
    end
    return {
        Id = id,
        Label = if type(raw.Label) == "string" then raw.Label else id,
        BaseXp = math.max(1, math.floor(tonumber(raw.BaseXp) or 100)),
        Growth = math.max(1, tonumber(raw.Growth) or 1.25),
        MaxLevel = math.max(1, math.floor(tonumber(raw.MaxLevel) or 50)),
        Milestones = milestones,
    }
end

return TrackDef
