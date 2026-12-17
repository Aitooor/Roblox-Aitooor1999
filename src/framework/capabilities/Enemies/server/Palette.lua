--!strict
-- Archetype color palettes.

local Waves = require(game:GetService("ReplicatedStorage").Framework.Capability.Enemies.Waves)

local Palette: { [Waves.Archetype]: { body: Color3, armor: Color3, eye: Color3 } } = {
    Chaser = {
        body = Color3.fromRGB(196, 44, 72),
        armor = Color3.fromRGB(48, 36, 56),
        eye = Color3.fromRGB(255, 224, 96),
    },
    Ranged = {
        body = Color3.fromRGB(128, 52, 186),
        armor = Color3.fromRGB(38, 24, 58),
        eye = Color3.fromRGB(255, 76, 76),
    },
    Brute = {
        body = Color3.fromRGB(150, 56, 36),
        armor = Color3.fromRGB(64, 48, 42),
        eye = Color3.fromRGB(255, 160, 48),
    },
    Boss = {
        body = Color3.fromRGB(168, 28, 54),
        armor = Color3.fromRGB(40, 28, 48),
        eye = Color3.fromRGB(255, 232, 96),
    },
}

return Palette
