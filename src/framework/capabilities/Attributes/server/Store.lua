--!strict
-- Persistence adapter for player attribute sheets.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Derive = require(ReplicatedStorage.Framework.Capability.Attributes.Derive)
local Points = require(ReplicatedStorage.Framework.Capability.Attributes.Points)
local Types = require(ReplicatedStorage.Framework.Capability.Attributes.Types)

local Store = {}

local function counterOf(stats: { [string]: number }?, key: string, fallback: number): number
    if type(stats) ~= "table" then
        return fallback
    end
    local val = stats[key]
    return if type(val) == "number" then val else fallback
end

function Store.load(persistence: any, player: Player): Types.Sheet
    local profile = persistence.get(player)
    local stats = if type(profile) == "table" then profile.stats else nil
    local attr: { number } = {}
    for index, key in ipairs(Points.STAT_KEYS) do
        attr[index] = math.max(1, counterOf(stats, `Attr_{key}`, 1))
    end
    return {
        Base = math.max(1, counterOf(stats, "Attr_Base", 1)),
        Job = math.max(1, counterOf(stats, "Attr_Job", 1)),
        Points = math.max(0, counterOf(stats, "Attr_Points", 0)),
        Attr = attr,
        Weapon = "none",
    }
end

function Store.save(persistence: any, player: Player, sheet: Types.Sheet)
    for index, key in ipairs(Points.STAT_KEYS) do
        persistence.setCounter(player, `Attr_{key}`, sheet.Attr[index] or 1)
    end
    persistence.setCounter(player, "Attr_Base", sheet.Base)
    persistence.setCounter(player, "Attr_Job", sheet.Job)
    persistence.setCounter(player, "Attr_Points", sheet.Points)
end

function Store.payload(sheet: Types.Sheet, bonuses: { Types.Bonus }?, mod: Types.PassiveMod?): { [string]: any }
    return {
        Base = sheet.Base,
        Job = sheet.Job,
        Points = sheet.Points,
        Attr = sheet.Attr,
        Derived = Derive.calc(sheet, bonuses, mod),
    }
end

return Store
