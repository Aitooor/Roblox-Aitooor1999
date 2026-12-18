--!strict
-- Run headless: luau tests/capabilities/ScreenJuiceSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Presets = require("../../src/framework/capabilities/ScreenJuice/shared/Presets")

-- 1. All 7 presets exist and resolve cleanly
local expectedPresets = { "hit", "crit", "levelup", "fever", "chest", "robux", "damage" }
for _, name in ipairs(expectedPresets) do
    Assert.isTrue(Presets.DEFAULTS[name] ~= nil, `default preset exists for {name}`)
    local resolved = Presets.presetOf(nil, name)
    Assert.equal(#resolved.color, 3, `{name} has RGB color tuple`)
    Assert.isTrue(resolved.opacity > 0 and resolved.opacity <= 1, `{name} opacity in (0, 1]`)
    Assert.isTrue(resolved.duration >= 0.04, `{name} duration >= 0.04`)
end

-- Unknown preset falls back to hit
local fallback = Presets.presetOf(nil, "nonexistent")
Assert.equal(fallback.opacity, Presets.DEFAULTS.hit.opacity, "unknown preset falls back to hit")

-- 2. normalise defaults and custom config clamping
local defCfg = Presets.normalise(nil)
Assert.isTrue(defCfg.Enabled, "enabled by default")
Assert.equal(defCfg.Intensity, 1.0, "default Intensity = 1.0")

local customCfg = Presets.normalise({
    ScreenJuice = {
        Enabled = true,
        Intensity = 5.0,
        MaxFovPunch = 50,
        MaxOpacity = 0.5,
        Presets = {
            hit = { opacity = 0.4, fovPunch = 12, color = { 300, -10, 128 } },
        },
    },
})
Assert.equal(customCfg.Intensity, 2.0, "Intensity clamped to 2.0")
Assert.equal(customCfg.MaxFovPunch, 30, "MaxFovPunch clamped to 30")
Assert.equal(customCfg.MaxOpacity, 0.5, "MaxOpacity respected")
Assert.equal(customCfg.Presets.hit.color[1], 255, "color R clamped to 255")
Assert.equal(customCfg.Presets.hit.color[2], 0, "color G clamped to 0")
Assert.equal(customCfg.Presets.hit.color[3], 128, "color B preserved")

-- 3. comboPitch escalation and clamping
Assert.equal(Presets.comboPitch(0), 1.0, "streak 0 stays at basePitch")
Assert.equal(Presets.comboPitch(1), 1.0, "streak 1 stays at basePitch")
Assert.isTrue(math.abs(Presets.comboPitch(2) - 1.06) < 0.0001, "streak 2 escalates by 1 step")
Assert.isTrue(math.abs(Presets.comboPitch(5) - 1.24) < 0.0001, "streak 5 escalates by 4 steps")
Assert.equal(Presets.comboPitch(100), 1.75, "high streak clamps to default maxPitch 1.75")
Assert.equal(Presets.comboPitch(10, 1.1, 0.1, 1.5), 1.5, "custom comboPitch clamps to custom maxPitch")

-- 4. buildPulse overrides, intensity scaling, and clamping
local pulse = Presets.buildPulse(
    { ScreenJuice = { Intensity = 1.5, MaxOpacity = 0.5, MaxFovPunch = 12 } },
    "crit",
    { streak = 4, vignette = true, duration = 0.3 }
)
Assert.isTrue(pulse.enabled, "pulse enabled")
Assert.equal(pulse.preset, "crit", "pulse preset name preserved")
Assert.equal(pulse.opacity, 0.5, "pulse opacity scaled & clamped to MaxOpacity")
Assert.equal(pulse.fovPunch, 9, "pulse fovPunch scaled by Intensity (6 * 1.5 = 9)")
Assert.isTrue(pulse.vignette, "pulse vignette override applied")
Assert.equal(pulse.duration, 0.3, "pulse duration override applied")
Assert.isTrue(math.abs(pulse.pitch - 1.18) < 0.0001, "pulse streak=4 computes comboPitch 1.18")

-- Disabled config produces enabled = false
local disabledPulse = Presets.buildPulse({ ScreenJuice = { Enabled = false } }, "hit")
Assert.isTrue(not disabledPulse.enabled, "disabled config sets pulse.enabled = false")

print("ScreenJuice/Spec tests passed")
