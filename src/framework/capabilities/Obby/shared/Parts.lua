--!strict
-- Normalises the physical pieces of a course: platforms, killbricks and jump pads.

local Types = require("./Types")
local Validation = require("./Validation")

local Parts = {}

function Parts.platforms(rawList: any): { Types.Platform }
    local out: { Types.Platform } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("platform entry must be a table", 3)
        end
        local id = Validation.nonEmpty(raw.Id, "platform Id")
        if seen[id] then
            error(`duplicate platform id: {id}`, 3)
        end
        seen[id] = true
        table.insert(out, {
            Id = id,
            Position = Validation.vec3(raw.Position, `platform {id} Position`, { 0, 2, 0 }, false),
            Size = Validation.vec3(raw.Size, `platform {id} Size`, { 10, 2, 10 }, true),
            Color = Validation.rgb(raw.Color, `platform {id} Color`, { 85, 145, 195 }),
        })
    end
    return out
end

function Parts.killbricks(rawList: any): { Types.Killbrick }
    local out: { Types.Killbrick } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("killbrick entry must be a table", 3)
        end
        local id = Validation.nonEmpty(raw.Id, "killbrick Id")
        if seen[id] then
            error(`duplicate killbrick id: {id}`, 3)
        end
        seen[id] = true
        table.insert(out, {
            Id = id,
            Position = Validation.vec3(raw.Position, `killbrick {id} Position`, { 0, 3, 0 }, false),
            Size = Validation.vec3(raw.Size, `killbrick {id} Size`, { 8, 1, 2 }, true),
        })
    end
    return out
end

function Parts.jumpPads(rawList: any): { Types.JumpPad }
    local out: { Types.JumpPad } = {}
    local seen: { [string]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("jump pad entry must be a table", 3)
        end
        local id = Validation.nonEmpty(raw.Id, "jump pad Id")
        if seen[id] then
            error(`duplicate jump pad id: {id}`, 3)
        end
        seen[id] = true
        local boost = if raw.BoostVelocity == nil then 90 else raw.BoostVelocity
        if type(boost) ~= "number" or boost ~= boost or boost <= 0 then
            error(`jump pad {id} BoostVelocity must be positive`, 3)
        end
        table.insert(out, {
            Id = id,
            Position = Validation.vec3(raw.Position, `jump pad {id} Position`, { 0, 3, 0 }, false),
            Size = Validation.vec3(raw.Size, `jump pad {id} Size`, { 6, 1, 6 }, true),
            BoostVelocity = boost,
        })
    end
    return out
end

return Parts
