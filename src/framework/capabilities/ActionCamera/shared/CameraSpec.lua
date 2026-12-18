--!strict
-- Pure camera spec facade for ActionCamera: no Roblox APIs, deterministic, unit-tested.

local CameraModes = require("./CameraModes")
local CameraPresets = require("./CameraPresets")
local CameraResolver = require("./CameraResolver")
local CameraTypes = require("./CameraTypes")

export type CameraMode = CameraTypes.CameraMode
export type Preset = CameraTypes.Preset
export type Spec = CameraTypes.Spec

local CameraSpec = {}

CameraSpec.PRESETS = CameraPresets
CameraSpec.isValidMode = CameraModes.isValid
CameraSpec.nextMode = CameraModes.nextMode
CameraSpec.resolve = CameraResolver.resolve

return CameraSpec
