--!strict
-- Run headless: luau tests/capabilities/FloatingTextSpec.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Spec = require("../../src/framework/capabilities/FloatingText/shared/Spec")

local defaults = Spec.normalise(nil)
Assert.equal(defaults.MaxActive, 24, "default MaxActive")
Assert.equal(defaults.Duration, 0.95, "default Duration")
Assert.equal(defaults.RiseHeight, 3.2, "default RiseHeight")

-- Presets
local normalStyle = Spec.styleOf(defaults, "normal")
Assert.equal(normalStyle.Color[1], 255, "normal R")
Assert.equal(normalStyle.Scale, 1.0, "normal Scale")

local critStyle = Spec.styleOf(defaults, "crit")
Assert.equal(critStyle.Scale, 1.5, "crit Scale")
Assert.equal(critStyle.Prefix, "CRIT! ", "crit Prefix")

local coinStyle = Spec.styleOf(defaults, "coin")
Assert.equal(coinStyle.Prefix, "+", "coin Prefix")

local xpStyle = Spec.styleOf(defaults, "xp")
Assert.equal(xpStyle.Prefix, "+", "xp Prefix")
Assert.equal(xpStyle.Color[3], 255, "xp B")

local healStyle = Spec.styleOf(defaults, "heal")
Assert.equal(healStyle.Prefix, "+", "heal Prefix")
Assert.equal(healStyle.Color[2], 240, "heal G")

local feverStyle = Spec.styleOf(defaults, "fever")
Assert.equal(feverStyle.Scale, 1.7, "fever Scale")

local luckyStyle = Spec.styleOf(defaults, "lucky")
Assert.equal(luckyStyle.Scale, 1.8, "lucky Scale")

-- Unknown kind falls back to normal
local fallbackStyle = Spec.styleOf(defaults, "nonexistent")
Assert.equal(fallbackStyle.Scale, 1.0, "unknown kind falls back to normal")

-- Formatting
Assert.equal(Spec.format("normal", 42), "42", "normal number format")
Assert.equal(Spec.format("crit", 249.6), "CRIT! 250", "crit rounds and prefixes")
Assert.equal(Spec.format("coin", 15), "+15", "coin format")
Assert.equal(Spec.format("xp", 100), "+100", "xp format")
Assert.equal(Spec.format("heal", 35), "+35", "heal format")
Assert.equal(Spec.format("fever", 999), "999", "fever format")
Assert.equal(Spec.format("lucky", 777), "777", "lucky format")
Assert.equal(Spec.format("crit", 100, "MEGA!"), "MEGA!", "customText overrides formatting")

-- Payload clamping
local clampedPos = Spec.buildPayload({ 200000, -500000, 0 / 0 }, "crit", 120)
Assert.equal(clampedPos.position[1], 100000, "clamps +X to 100000")
Assert.equal(clampedPos.position[2], -100000, "clamps -Y to -100000")
Assert.equal(clampedPos.position[3], 0, "replaces NaN Z with 0")
Assert.equal(clampedPos.kind, "crit", "preserves kind")
Assert.equal(clampedPos.text, "CRIT! 120", "formats payload text")

local xyzPayload = Spec.buildPayload({ X = 12, Y = 4, Z = -8 }, "", 5)
Assert.equal(xyzPayload.position[1], 12, "reads X field")
Assert.equal(xyzPayload.position[2], 4, "reads Y field")
Assert.equal(xyzPayload.position[3], -8, "reads Z field")
Assert.equal(xyzPayload.kind, "normal", "empty kind defaults to normal")

local longText = string.rep("A", 120)
local longPayload = Spec.buildPayload({ 0, 0, 0 }, "normal", 0, longText)
Assert.equal(#longPayload.text, 64, "clamps text to 64 chars")

-- Config clamping & custom styles
local custom = Spec.normalise({
    FloatingText = {
        MaxActive = 500,
        Duration = 0.05,
        RiseHeight = 99,
        Styles = {
            crit = { Color = { 300, -10, 128 }, Scale = 2.0 },
            poison = { Color = { 140, 60, 220 }, Scale = 1.25, Prefix = "PSN " },
        },
    },
})
Assert.equal(custom.MaxActive, 100, "clamps MaxActive to 100")
Assert.equal(custom.Duration, 0.2, "clamps Duration to 0.2")
Assert.equal(custom.RiseHeight, 20.0, "clamps RiseHeight to 20")

local customCrit = Spec.styleOf(custom, "crit")
Assert.equal(customCrit.Color[1], 255, "clamps R to 255")
Assert.equal(customCrit.Color[2], 0, "clamps G to 0")
Assert.equal(customCrit.Scale, 2.0, "overrides crit scale")
Assert.equal(customCrit.Prefix, "CRIT! ", "preserves default prefix when omitted")

local poisonStyle = Spec.styleOf(custom, "poison")
Assert.equal(poisonStyle.Color[1], 140, "custom style R")
Assert.equal(poisonStyle.Scale, 1.25, "custom style Scale")
Assert.equal(poisonStyle.Prefix, "PSN ", "custom style Prefix")

print("FloatingText/Spec tests passed")
