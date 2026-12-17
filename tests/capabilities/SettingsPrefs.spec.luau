--!strict
-- Run headless: luau tests/capabilities/SettingsPrefs.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Prefs = require("../../src/framework/capabilities/Settings/shared/Prefs")

local defaults = Prefs.defaults(nil)
Assert.equal(defaults.MusicEnabled, true, "music defaults to enabled")
Assert.equal(defaults.SfxEnabled, true, "sfx defaults to enabled")
Assert.equal(defaults.LowGraphics, false, "low graphics defaults to disabled")
Assert.equal(defaults.CameraMode, "ThirdPerson", "camera mode defaults to ThirdPerson")

local toggledMusic = Prefs.toggle(defaults, "MusicEnabled")
Assert.equal(toggledMusic.MusicEnabled, false, "toggling music flips it to false")
Assert.equal(defaults.MusicEnabled, true, "toggle does not mutate input state")

local toggledSfx = Prefs.toggle(toggledMusic, "SfxEnabled")
Assert.equal(toggledSfx.SfxEnabled, false, "toggling sfx flips it to false")

local toggledLow = Prefs.toggle(toggledSfx, "LowGraphics")
Assert.equal(toggledLow.LowGraphics, true, "toggling low graphics flips it to true")

local toggledCam = Prefs.toggle(toggledLow, "CameraMode")
Assert.equal(toggledCam.CameraMode, "OverShoulder", "toggling camera mode advances to next mode")

local overriddenCam = Prefs.toggle(toggledCam, "CameraMode", "Isometric")
Assert.equal(overriddenCam.CameraMode, "Isometric", "camera mode supports explicit override")

local stats = {
    [Prefs.counterKey("MusicEnabled")] = Prefs.toCounterValue("MusicEnabled", false),
    [Prefs.counterKey("SfxEnabled")] = Prefs.toCounterValue("SfxEnabled", true),
    [Prefs.counterKey("LowGraphics")] = Prefs.toCounterValue("LowGraphics", true),
    [Prefs.counterKey("CameraMode")] = Prefs.toCounterValue("CameraMode", "Isometric"),
}
local restored = Prefs.fromStats(stats, nil)
Assert.equal(restored.MusicEnabled, false, "restores MusicEnabled=false from stats")
Assert.equal(restored.SfxEnabled, true, "restores SfxEnabled=true from stats")
Assert.equal(restored.LowGraphics, true, "restores LowGraphics=true from stats")
Assert.equal(restored.CameraMode, "Isometric", "restores CameraMode from stats")

Assert.equal(Prefs.formatValue(restored, "MusicEnabled"), "OFF", "formats false boolean as OFF")
Assert.equal(Prefs.formatValue(restored, "SfxEnabled"), "ON", "formats true boolean as ON")
Assert.equal(Prefs.formatValue(restored, "CameraMode"), "Isometric", "formats CameraMode as mode string")

local okBad = pcall(function()
    Prefs.toggle(defaults, "UnknownSetting")
end)
Assert.equal(okBad, false, "rejects unknown setting key")

print("Settings/Prefs tests passed")
