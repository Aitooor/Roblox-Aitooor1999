--!strict
-- Pure procedural R15 Motor6D pose dispatcher for all built-in emotes.

local PosesA = require("./PosesA")
local PosesB = require("./PosesB")

local Keyframes = {}

export type JointPose = {
    rx: number,
    ry: number,
    rz: number,
    py: number?,
}

export type RigPose = { [string]: JointPose }

local EVALUATORS: { [string]: (number) -> RigPose } = table.clone(PosesA :: any)
for id, fn in pairs(PosesB :: any) do
    EVALUATORS[id] = fn
end

function Keyframes.evaluate(emoteId: string, t: number): RigPose
    local fn = EVALUATORS[emoteId]
    if fn then
        return fn(t)
    end
    return {}
end

return Keyframes
