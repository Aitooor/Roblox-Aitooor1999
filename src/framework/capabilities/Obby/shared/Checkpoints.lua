--!strict
-- Normalises the ordered checkpoints of a course.

local Types = require("./Types")
local Validation = require("./Validation")

local Checkpoints = {}

function Checkpoints.normalise(rawList: any): { Types.Checkpoint }
    local out: { Types.Checkpoint } = {}
    local seen: { [number]: boolean } = {}
    for _, raw in ipairs(rawList) do
        if type(raw) ~= "table" then
            error("checkpoint entry must be a table", 3)
        end
        local index = Validation.whole(raw.Index, "checkpoint Index", 1)
        if seen[index] then
            error(`duplicate checkpoint index: {index}`, 3)
        end
        seen[index] = true
        local reward = Validation.whole(if raw.Reward == nil then 0 else raw.Reward, `checkpoint {index} Reward`, 0)
        table.insert(out, {
            Index = index,
            Position = Validation.vec3(raw.Position, `checkpoint {index} Position`, { 0, 3.5, 0 }, false),
            Size = Validation.vec3(raw.Size, `checkpoint {index} Size`, { 6, 1, 6 }, true),
            Reward = reward,
            IsFinish = raw.IsFinish == true,
        })
    end
    if #out == 0 then
        error("obby course must have at least one checkpoint", 3)
    end
    table.sort(out, function(a: Types.Checkpoint, b: Types.Checkpoint): boolean
        return a.Index < b.Index
    end)
    return out
end

return Checkpoints
