--!strict
-- Headless spec for MapKit/shared/PrefabSpec.lua and Topbar/shared/Spec.lua

local PrefabSpec = require("../../src/framework/capabilities/MapKit/shared/PrefabSpec")
local TopbarSpec = require("../../src/framework/capabilities/Topbar/shared/Spec")

local stalls = PrefabSpec.normaliseList({
    { id = "free", title = "FREE CHEST", x = 18, z = -12, accentHex = "#37e083" },
    { invalid = true },
})
assert(#stalls == 1, "expected 1 valid stall")
assert(stalls[1].width == 11 and stalls[1].depth == 8, "expected default stall dimensions")

local icons = TopbarSpec.resolve({
    { id = "mute", label = "Audio", action = "toggleAudio", align = "Right" },
    { id = "" },
})
assert(#icons == 1 and icons[1].align == "Right", "expected 1 valid topbar icon")

print("mapkit_layout.spec PASS")
