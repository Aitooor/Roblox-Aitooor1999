--!strict
-- Run headless: luau tests/capabilities/ActionCameraSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local CameraSpec = require("../../src/framework/capabilities/ActionCamera/shared/CameraSpec")

local defaults = CameraSpec.resolve(nil)
Assert.equal(defaults.Height, 34, "default camera height")
Assert.equal(defaults.Fov, 55, "default FOV")
Assert.isTrue(defaults.ShowAimRing, "aim ring enabled by default")

local custom = CameraSpec.resolve({
    ActionCamera = { Height = 40, BackOffset = 28, Fov = 120, ShowAimRing = false },
})
Assert.equal(custom.Height, 40, "respects custom height")
Assert.equal(custom.Fov, 90, "clamps FOV to 90")
Assert.isTrue(not custom.ShowAimRing, "respects ShowAimRing = false")

print("ActionCamera/Spec tests passed")
