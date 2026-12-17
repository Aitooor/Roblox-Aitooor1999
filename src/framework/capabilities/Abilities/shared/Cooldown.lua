--!strict
-- Pure cooldown tracker for Abilities: no Roblox APIs, deterministic, unit-tested.

local Cooldown = {}

export type AbilityId = "Dash" | "Shockwave" | "Heal"

export type AbilityDef = {
    Id: AbilityId,
    Label: string,
    KeyHint: string,
    Cooldown: number,
}

export type Tracker = {
    readyAt: { [string]: number },
}

Cooldown.ORDER = { "Dash", "Shockwave", "Heal" } :: { AbilityId }

Cooldown.ABILITIES = {
    Dash = {
        Id = "Dash",
        Label = "Dash",
        KeyHint = "SHIFT",
        Cooldown = 3,
    },
    Shockwave = {
        Id = "Shockwave",
        Label = "Shock",
        KeyHint = "Q",
        Cooldown = 8,
    },
    Heal = {
        Id = "Heal",
        Label = "Heal",
        KeyHint = "E",
        Cooldown = 12,
    },
} :: { [AbilityId]: AbilityDef }

function Cooldown.isValid(id: any): boolean
    return type(id) == "string" and (Cooldown.ABILITIES :: { [string]: AbilityDef })[id] ~= nil
end

function Cooldown.duration(id: AbilityId): number
    local def = (Cooldown.ABILITIES :: { [string]: AbilityDef })[id]
    return if def then def.Cooldown else 0
end

function Cooldown.new(): Tracker
    return {
        readyAt = {},
    }
end

function Cooldown.remaining(tracker: Tracker, id: AbilityId, now: number): number
    if not Cooldown.isValid(id) then
        return 0
    end
    local readyAt = tracker.readyAt[id] or 0
    return math.max(0, readyAt - now)
end

function Cooldown.canCast(tracker: Tracker, id: AbilityId, now: number): boolean
    if not Cooldown.isValid(id) then
        return false
    end
    return Cooldown.remaining(tracker, id, now) <= 0
end

function Cooldown.recordCast(tracker: Tracker, id: AbilityId, now: number, customDuration: number?): boolean
    if not Cooldown.canCast(tracker, id, now) then
        return false
    end
    local cd = if type(customDuration) == "number" and customDuration >= 0
        then customDuration
        else Cooldown.duration(id)
    tracker.readyAt[id] = now + cd
    return true
end

function Cooldown.reset(tracker: Tracker)
    table.clear(tracker.readyAt)
end

return Cooldown
