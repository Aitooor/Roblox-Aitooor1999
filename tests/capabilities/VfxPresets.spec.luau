--!strict
-- Run headless: luau tests/capabilities/VfxPresets.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Presets = require("../../src/framework/capabilities/Vfx/shared/Presets")

-- All four core presets exist with valid specs.
local expectedNames = { "Burst", "LevelUp", "Shake", "Unlock" }
local names = Presets.names()
Assert.equal(#names, #expectedNames, "four built-in VFX presets")
for i, expected in ipairs(expectedNames) do
    Assert.equal(names[i], expected, `preset {i} is {expected}`)
    local spec = Presets.get(expected)
    Assert.isTrue(spec ~= nil, `{expected} preset resolves`)
    Assert.isTrue((spec :: Presets.EffectSpec).Duration > 0, `{expected} has positive duration`)
end

Assert.equal((Presets.get("Burst") :: Presets.EffectSpec).Kind, "Burst", "Burst uses Burst kind")
Assert.equal((Presets.get("Shake") :: Presets.EffectSpec).Kind, "Shake", "Shake uses Shake kind")
Assert.isTrue((Presets.get("Shake") :: Presets.EffectSpec).Intensity > 0, "Shake has positive intensity")
Assert.equal(Presets.get("Missing"), nil, "unknown preset returns nil")
Assert.equal(Presets.get(42), nil, "non-string preset returns nil")

-- Config overrides merge cleanly over defaults.
local normalised = Presets.normalise({
    Vfx = {
        Burst = { Radius = 9, Count = 12 },
        Custom = { Kind = "Shake", Duration = 0.4, Intensity = 0.5 },
    },
})
Assert.equal(normalised.Burst.Radius, 9, "override updates radius")
Assert.equal(normalised.Burst.Count, 12, "override updates count")
Assert.equal(normalised.Custom.Kind, "Shake", "custom preset is registered")
Assert.equal(normalised.LevelUp.Kind, "Burst", "unmodified presets remain intact")

-- Shake offset decays over duration and is zero outside [0, duration).
local x0, y0 = Presets.shakeOffset(0, 0.25, 0.4, 1)
local xMid, yMid = Presets.shakeOffset(0.125, 0.25, 0.4, 1)
local xEnd, yEnd = Presets.shakeOffset(0.25, 0.25, 0.4, 1)
Assert.isTrue(math.abs(x0) <= 0.4 and math.abs(y0) <= 0.4, "initial shake within intensity bounds")
Assert.isTrue(math.abs(xMid) <= 0.21 and math.abs(yMid) <= 0.21, "midpoint shake decays by half")
Assert.equal(xEnd, 0, "shake x is zero at end")
Assert.equal(yEnd, 0, "shake y is zero at end")

-- Invalid override durations are rejected.
local ok = pcall(function()
    Presets.normalise({ Vfx = { Burst = { Duration = 0 } } })
end)
Assert.isTrue(not ok, "zero duration override is rejected")

print("Vfx/Presets tests passed")
