--!strict
-- Run headless: luau tests/capabilities/AudioMix.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Mix = require("../../src/framework/capabilities/Audio/shared/Mix")

-- A game with no sounds is valid and simply plays nothing.
local empty = Mix.normalise(nil)
Assert.equal(empty.Ambient, nil, "no ambient by default")
Assert.equal(#empty.Hooks, 0, "and no hooks")

local spec = Mix.normalise({
    Audio = {
        Ambient = { SoundId = "rbxassetid://123456", Volume = 0.4 },
        Sfx = {
            Collect = { SoundId = "rbxassetid://789", Volume = 0.6, Pitch = 1.2 },
        },
        Hooks = {
            { Capability = "Collectables", Signal = "collected", Sfx = "Collect" },
        },
    },
})
Assert.equal(spec.Ambient.SoundId, "rbxassetid://123456", "the ambient id is kept")
Assert.equal(spec.Ambient.Looped, true, "an ambient loops by default")
Assert.equal(spec.Sfx.Collect.Pitch, 1.2, "a configured pitch is kept")
Assert.equal(spec.Sfx.Collect.Looped, false, "an SFX does not loop by default")
Assert.equal(#spec.Hooks, 1, "the hook is kept")
Assert.equal(spec.Hooks[1].Signal, "collected", "with its signal name")

-- Defaults where a game says nothing.
Assert.equal(spec.Ambient.Volume, 0.4, "a configured volume is kept")
Assert.equal(
    Mix.normalise({ Audio = { Ambient = { SoundId = "rbxassetid://1" } } }).Ambient.Volume,
    0.5,
    "a volume has a default"
)

-- A SoundId must be an id; anything else would just play silence.
local function rejects(value: any): boolean
    local ok = pcall(function()
        Mix.normalise(value)
    end)
    return not ok
end

Assert.isTrue(rejects({ Audio = { Ambient = { SoundId = "12345" } } }), "a bare number is refused")
Assert.isTrue(rejects({ Audio = { Ambient = { SoundId = "rbxassetid://abc" } } }), "a non-numeric id is refused")
Assert.isTrue(rejects({ Audio = { Sfx = { Bad = { SoundId = "" } } } }), "an empty id is refused")
Assert.isTrue(
    rejects({
        Audio = {
            Sfx = { Bad = { SoundId = "rbxassetid://1" } },
            Hooks = { { Capability = "X", Signal = "y", Sfx = "Missing" } },
        },
    }),
    "a hook pointing at an unknown sound is refused"
)
Assert.isTrue(
    rejects({ Audio = { Hooks = { { Capability = "", Signal = "y", Sfx = "z" } } } }),
    "a hook needs a capability"
)
Assert.isTrue(rejects({ Audio = "nope" }), "Audio must be a table, not a name")
Assert.isTrue(
    rejects({
        Audio = {
            Sfx = { Hit = { SoundId = "rbxassetid://1" } },
            Hooks = {
                { Capability = "Shop", Signal = "purchased", Sfx = "Hit" },
                { Capability = "Shop", Signal = "purchased", Sfx = "Hit" },
            },
        },
    }),
    "the same signal cannot be hooked twice"
)

-- Volumes and pitches are clamped, never trusted.
Assert.equal(Mix.volume(-1, 0), 0, "a negative volume is silence")
Assert.equal(Mix.volume(0, -0.5), 0, "a negative change cannot go below silence")
Assert.equal(Mix.volume(10, 0.5), 3, "a huge volume is capped")
Assert.equal(Mix.volume(1, 0.5), 1.5, "and a sane one adds up")
Assert.equal(Mix.clampPitch(0.1), 0.5, "a pitch below the floor is raised")
Assert.equal(Mix.clampPitch(9), 2, "a pitch above the ceiling is lowered")
Assert.equal(Mix.clampPitch(1), 1, "a normal pitch is kept")

-- A fade interpolates and clamps, so an ambient crossfade cannot overshoot.
Assert.equal(Mix.fade(0, 1, 0.5), 0.5, "a fade halfway")
Assert.equal(Mix.fade(0, 1, -1), 0, "a fade clamps below")
Assert.equal(Mix.fade(0, 1, 2), 1, "a fade clamps above")

print("Audio/Mix tests passed")
