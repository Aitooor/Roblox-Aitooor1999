--!strict
-- Pure radial wheel slot logic (1..8) and circular layout offsets.

local WheelSlots = {}

WheelSlots.MAX_SLOTS = 8

function WheelSlots.defaultWheel(catalog: { any }): { [number]: string }
    local wheel: { [number]: string } = {}
    local slot = 1
    for _, emote in ipairs(catalog) do
        if type(emote) == "table" and (emote.Cost or 0) <= 0 and slot <= WheelSlots.MAX_SLOTS then
            wheel[slot] = emote.Id
            slot += 1
        end
    end
    return wheel
end

function WheelSlots.findSlot(wheel: { [number]: string }, emoteId: string): number?
    for slot = 1, WheelSlots.MAX_SLOTS do
        if wheel[slot] == emoteId then
            return slot
        end
    end
    return nil
end

function WheelSlots.firstEmpty(wheel: { [number]: string }): number?
    for slot = 1, WheelSlots.MAX_SLOTS do
        if wheel[slot] == nil then
            return slot
        end
    end
    return nil
end

function WheelSlots.equip(
    wheel: { [number]: string },
    owned: { [string]: boolean },
    emoteId: string,
    preferredSlot: number?
): (boolean, number?, string?)
    if owned[emoteId] ~= true then
        return false, nil, "not owned"
    end
    local existing = WheelSlots.findSlot(wheel, emoteId)
    if existing then
        wheel[existing] = nil :: any
    end
    local target: number
    if type(preferredSlot) == "number" then
        target = math.clamp(math.floor(preferredSlot), 1, WheelSlots.MAX_SLOTS)
    else
        target = WheelSlots.firstEmpty(wheel) or WheelSlots.MAX_SLOTS
    end
    wheel[target] = emoteId
    return true, target, nil
end

function WheelSlots.unequip(wheel: { [number]: string }, slot: number): boolean
    if type(slot) ~= "number" then
        return false
    end
    local clamped = math.floor(slot)
    if clamped < 1 or clamped > WheelSlots.MAX_SLOTS or wheel[clamped] == nil then
        return false
    end
    wheel[clamped] = nil :: any
    return true
end

function WheelSlots.radialOffset(index: number, total: number, radius: number): (number, number)
    local count = math.max(1, total)
    local angle = -math.pi / 2 + (index - 1) * (2 * math.pi / count)
    return math.cos(angle) * radius, math.sin(angle) * radius
end

return WheelSlots
