--!strict
-- Camera mode registry, validation, and cycling helpers.

local CameraTypes = require("./CameraTypes")

type CameraMode = CameraTypes.CameraMode

local ALL_MODES: { CameraMode } = {
    "TopDown",
    "Isometric",
    "ThirdPerson",
    "OverShoulder",
    "ThirdPersonWide",
    "FirstPerson",
    "FirstPersonBob",
}

local MODE_SET: { [string]: boolean } = {}
for _, mode in ipairs(ALL_MODES) do
    MODE_SET[mode] = true
end

local CameraModes = {}

CameraModes.ALL = ALL_MODES

function CameraModes.isValid(mode: any): boolean
    return type(mode) == "string" and MODE_SET[mode] == true
end

function CameraModes.nextMode(current: CameraMode, allowed: { CameraMode }?): CameraMode
    local list = if allowed and #allowed > 0 then allowed else ALL_MODES
    for index, mode in ipairs(list) do
        if mode == current then
            local nextIndex = (index % #list) + 1
            return list[nextIndex]
        end
    end
    return list[1]
end

function CameraModes.resolveCycleModes(raw: any): { CameraMode }
    if type(raw) ~= "table" then
        return table.clone(ALL_MODES)
    end
    local modes: { CameraMode } = {}
    for _, item in ipairs(raw) do
        if type(item) == "string" and MODE_SET[item] then
            table.insert(modes, item :: CameraMode)
        end
    end
    if #modes == 0 then
        return table.clone(ALL_MODES)
    end
    return modes
end

return CameraModes
