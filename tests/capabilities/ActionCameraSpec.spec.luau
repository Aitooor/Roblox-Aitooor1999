--!strict
-- Run headless: luau tests/capabilities/ActionCameraSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local CameraSpec = require("../../src/framework/capabilities/ActionCamera/shared/CameraSpec")

local defaults = CameraSpec.resolve(nil)
Assert.equal(defaults.Height, 34, "default camera height")
Assert.equal(defaults.Fov, 55, "default FOV")
Assert.isTrue(defaults.ShowAimRing, "aim ring enabled by default")
Assert.equal(defaults.Mode, "TopDown", "default mode is TopDown")
Assert.isTrue(defaults.AllowSwitch, "AllowSwitch defaults to true")
Assert.equal(#defaults.CycleModes, 7, "all 7 modes in default CycleModes")

local custom = CameraSpec.resolve({
    ActionCamera = { Height = 40, BackOffset = 28, Fov = 120, ShowAimRing = false, AllowSwitch = false },
})
Assert.equal(custom.Height, 40, "respects custom height")
Assert.equal(custom.Fov, 90, "clamps FOV to 90")
Assert.isTrue(not custom.ShowAimRing, "respects ShowAimRing = false")
Assert.isTrue(not custom.AllowSwitch, "respects AllowSwitch = false")

-- All 7 presets exist
local expectedModes: { CameraSpec.CameraMode } = {
    "TopDown",
    "Isometric",
    "ThirdPerson",
    "OverShoulder",
    "ThirdPersonWide",
    "FirstPerson",
    "FirstPersonBob",
}
for _, mode in ipairs(expectedModes) do
    Assert.isTrue(CameraSpec.PRESETS[mode] ~= nil, `preset exists for {mode}`)
    local resolved = CameraSpec.resolve({ ActionCamera = { Mode = mode } })
    Assert.equal(resolved.Mode, mode, `resolves mode {mode}`)
end

-- OverShoulder preset defaults
local shoulder = CameraSpec.resolve({ ActionCamera = { Mode = "OverShoulder" } })
Assert.equal(shoulder.SideOffset, 2.2, "OverShoulder SideOffset")

-- nextMode cycling and wrapping
Assert.equal(CameraSpec.nextMode("TopDown"), "Isometric", "nextMode TopDown -> Isometric")
Assert.equal(CameraSpec.nextMode("FirstPersonBob"), "TopDown", "nextMode wraps around")
Assert.equal(
    CameraSpec.nextMode("TopDown", { "TopDown", "ThirdPerson" }),
    "ThirdPerson",
    "nextMode respects custom allowed list"
)
Assert.equal(
    CameraSpec.nextMode("Isometric", { "TopDown", "ThirdPerson" }),
    "TopDown",
    "nextMode falls back to first allowed when current not in list"
)

print("ActionCamera/Spec tests passed")
