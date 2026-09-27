# Roblox GameFramework — Audio Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give a game sound without a game writing any: `capabilities/Audio` plays a looped ambient track and fires SFX when the capabilities a game already composed do something (a pickup, a purchase, a daily reward) — driven by config hooks, at **zero cost** and without ever uploading audio.

**Architecture:** Audio is a client thing that is told what happened by the server, so `Audio` has both realms: the **server** part resolves the configured hooks against the composed capabilities (lazily, like `Hud` does) and fires a small remote; the **client** part owns the `SoundService` groups, the ambient loop and the SFX playback. The catalogue and the volume maths are pure (`Mix.lua`) so a broken `SoundId` is caught while reading config, not by silence.

**Tech Stack:** Luau (`--!strict`), Rojo, Selene, StyLua, `luau` CLI, the framework from Plans 1–11.

**Spec:** `docs/specs/2026-09-27-roblox-gameframework-design.md` (§6 catalog — `Audio`; hard rule 10 — zero cost: audio is the one asset type that costs Robux to upload, so the framework only ever references catalog ids; §5.1 isolation)

## Global Constraints

- `--!strict`; English code/comments/docs; Conventional Commits; 4-space indent; double quotes.
- Pure trees stay pure and pass `luau-analyze`; a pure module never `require`s another (inject).
- **Zero cost, and this is the plan that makes it bite:** the framework **never uploads audio** (uploading
  costs Robux). A game references sounds by id from Roblox's own catalogue, so every `SoundId` in a game's
  config is a free asset the game's owner chose.
- **The agent does not invent asset ids.** The catalogue ships **empty** and the capability says so once at
  boot; filling it in is a human choice. What the pure part enforces is the **shape** (`rbxassetid://<digits>`),
  so a typo fails loudly instead of playing silence.
- A capability reaches another only through `ctx.get`; a hook naming a capability that is not composed is
  **skipped with a line in the log**, never a crash.
- Server authority and the counter namespace are untouched: `Audio` reads nothing from a profile.
- Numbers (volumes, pitches) live in config; volumes are clamped, never trusted.

## Review Focus

Failure modes this plan's logic will meet and no happy-path run covers (each gets a test in the owning task):

1. **A `SoundId` that is not an id** (`12345`, `rbxassetid://abc`, an empty string) → refused while reading
   the config instead of leaving the game silent (Task 1).
2. **A volume or pitch out of range** (negative, or a pitch that would make a sound unrecognisable) →
   clamped by the pure maths, so a config typo cannot make a game deafening (Task 1).
3. **A hook naming a capability the game did not compose** → skipped with a log line, so adding a sound hook
   never breaks a boot (Task 2).
4. **No sounds configured** → the capability composes, plays nothing, and says so once instead of pretending
   (Task 2).
5. **A signal fired for a player who has left** → the remote is not sent to a player who is gone, so nothing
   throws on a leaving character (Task 2).

---

## File Structure

| Path | Responsibility |
|---|---|
| `src/framework/capabilities/Audio/shared/{init,Mix}.lua` | Descriptor; the sound catalogue, the volume maths and the hook validation. |
| `src/framework/capabilities/Audio/server/init.lua` | Resolves the hooks and tells the client what to play. |
| `src/framework/capabilities/Audio/client/init.lua` | Owns the sound groups, the ambient loop and SFX playback. |
| `tests/capabilities/AudioMix.spec.luau` | Pure coverage. |
| `src/games/orb-rush/shared/Game.lua` | Composes it, with the catalogue left for the human to fill. |
| `docs/guides/how-to-create-a-game.md`, `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md` | Docs and index. |

---

### Task 1: `Audio/shared` (the catalogue and the maths, pure)

**Files:** create `Audio/shared/{init,Mix}.lua`; test `tests/capabilities/AudioMix.spec.luau`.

**Interfaces:**
- `Mix.normalise(config: any): Spec` where
  `Spec = { Ambient: Sound?, Sfx: { [string]: Sound }, Hooks: { Hook } }`,
  `Sound = { SoundId: string, Volume: number, Pitch: number, Looped: boolean }`,
  `Hook = { Capability: string, Signal: string, Sfx: string }`.
- `Mix.volume(base: number, delta: number): number` — clamped to `0..3`.
- `Mix.fade(from: number, to: number, alpha: number): number`.

- [ ] **Step 1: Write the failing test** — create `tests/capabilities/AudioMix.spec.luau`:

```lua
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
Assert.equal(Mix.normalise({ Audio = { Ambient = { SoundId = "rbxassetid://1" } } }).Ambient.Volume, 0.5,
    "a volume has a default")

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
    rejects({ Audio = { Sfx = { Bad = { SoundId = "rbxassetid://1" } }, Hooks = { { Capability = "X", Signal = "y", Sfx = "Missing" } } } }),
    "a hook pointing at an unknown sound is refused"
)
Assert.isTrue(
    rejects({ Audio = { Hooks = { { Capability = "", Signal = "y", Sfx = "z" } } } }),
    "a hook needs a capability"
)

-- Volumes and pitches are clamped, never trusted.
Assert.equal(Mix.volume(-1, 0.5), 0, "a negative volume is silence")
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
```

- [ ] **Step 2: Run it and verify it fails.**
- [ ] **Step 3: Implement.** Create `Audio/shared/init.lua`:

```lua
--!strict
-- Audio's descriptor: identity and composition facts for every realm.
--
-- Audio is a client thing that the server tells what happened, so both realms exist.
-- Nothing here depends on another capability at boot: the hooks are resolved lazily.

return {
    Id = "Audio",
    Depends = {},
    Priority = 0,
}
```

Create `Audio/shared/Mix.lua`:

```lua
--!strict
-- Pure audio catalogue and volume maths. The framework never uploads audio (that is
-- the one asset type Roblox charges for), so a game references catalog ids and this
-- checks their shape. No Roblox API.

local Mix = {}

export type Sound = {
    SoundId: string,
    Volume: number,
    Pitch: number,
    Looped: boolean,
}

export type Hook = {
    Capability: string,
    Signal: string,
    Sfx: string,
}

export type Spec = {
    Ambient: Sound?,
    Sfx: { [string]: Sound },
    Hooks: { Hook },
}

local MAX_VOLUME = 3
local MIN_PITCH = 0.5
local MAX_PITCH = 2
local DEFAULT_VOLUME = 0.5

local ASSET_ID = "^rbxassetid://%d+$"

local function soundId(value: any, label: string): string
    if type(value) ~= "string" or value:match(ASSET_ID) == nil then
        error(`{label}: SoundId must look like rbxassetid://123456`, 3)
    end
    return value
end

local function number(value: any, fallback: number, label: string): number
    if value == nil then
        return fallback
    end
    if type(value) ~= "number" or value ~= value then
        error(`{label} must be a number`, 3)
    end
    return value
end

function Mix.clampPitch(value: number): number
    return math.clamp(value, MIN_PITCH, MAX_PITCH)
end

function Mix.volume(base: number, delta: number?): number
    local from = math.clamp(number(base, DEFAULT_VOLUME, "the volume"), 0, MAX_VOLUME)
    local change = number(delta, 0, "the volume change")
    return math.clamp(from + change, 0, MAX_VOLUME)
end

function Mix.fade(from: number, to: number, alpha: number): number
    local clamped = math.clamp(alpha, 0, 1)
    return from + (to - from) * clamped
end

local function buildSound(configured: any, looped: boolean, label: string): Sound
    if type(configured) ~= "table" then
        error(`{label} must be a table`, 3)
    end
    return {
        SoundId = soundId(configured.SoundId, label),
        Volume = Mix.volume(configured.Volume),
        Pitch = Mix.clampPitch(number(configured.Pitch, 1, `{label}: Pitch`)),
        Looped = configured.Looped == true or looped,
    }
end

function Mix.normalise(config: any): Spec
    local configured: any = {}
    if type(config) == "table" and type(config.Audio) == "table" then
        configured = config.Audio
    end

    local ambient: Sound? = nil
    if configured.Ambient ~= nil then
        ambient = buildSound(configured.Ambient, true, "Audio.Ambient")
    end

    local sfx: { [string]: Sound } = {}
    if configured.Sfx ~= nil then
        if type(configured.Sfx) ~= "table" then
            error("Audio.Sfx must be a table of named sounds", 2)
        end
        for name, entry in pairs(configured.Sfx) do
            if type(name) ~= "string" or name == "" then
                error("an SFX needs a name", 2)
            end
            sfx[name] = buildSound(entry, false, `Audio.Sfx.{name}`)
        end
    end

    local hooks: { Hook } = {}
    if configured.Hooks ~= nil then
        if type(configured.Hooks) ~= "table" then
            error("Audio.Hooks must be a list", 2)
        end
        for index, entry in ipairs(configured.Hooks :: { any }) do
            if type(entry) ~= "table" then
                error(`Audio.Hooks #{index} must be a table`, 2)
            end
            if type(entry.Capability) ~= "string" or entry.Capability == "" then
                error(`Audio.Hooks #{index} needs a Capability`, 2)
            end
            if type(entry.Signal) ~= "string" or entry.Signal == "" then
                error(`Audio.Hooks #{index} needs a Signal`, 2)
            end
            if type(entry.Sfx) ~= "string" or sfx[entry.Sfx] == nil then
                error(`Audio.Hooks #{index} names a sound that is not in Audio.Sfx`, 2)
            end
            table.insert(hooks, { Capability = entry.Capability, Signal = entry.Signal, Sfx = entry.Sfx })
        end
    end

    return { Ambient = ambient, Sfx = sfx, Hooks = hooks }
end

return Mix
```

- [ ] **Step 4: Run the test** — PASS. (Note: `Mix.clampPitch` and `Mix.volume` must be defined before
  `buildSound` uses them at run time, which they are; and `Mix.volume`'s second argument is optional so the
  old-style call still works.)
- [ ] **Step 5: Commit** —
  `git add src/framework/capabilities/Audio/shared tests/capabilities/AudioMix.spec.luau && git commit -m "feat(audio): add the pure sound catalogue and volume maths"`

---

### Task 2: The realm parts (the server tells, the client plays)

**Files:** create `Audio/server/init.lua`, `Audio/client/init.lua`.

**Interfaces:** the server part `{ Id = "Audio", Init }` returns
`{ spec = Mix.Spec, play: (player, sfxName) -> () }`; the client part `{ Id = "Audio", Init }` returns
`{ play: (name) -> () }` and plays the ambient on `Init`.

This binds Instances and remotes, so it has **no Luau unit test**; it is verified by the gate, by the build
and by the reviewer.

- [ ] **Step 1: Write the server part** — create `Audio/server/init.lua`:

```lua
--!strict
-- Audio (server): tells the client what to play. It reads the hooks the game declared
-- and connects them to whatever capabilities are composed, so a game gets sound for its
-- pickups and purchases without writing a line.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mix = require(ReplicatedStorage.Framework.Capabilities.Audio.Mix)

local Audio = { Id = "Audio" }
local DEFINITION = { Folder = "Audio", Events = { "Play" }, Functions = {} }

function Audio.Init(ctx: any): any
    local spec = Mix.normalise(ctx.Config)
    local log = ctx.Logger
    local remotes = ctx.Remotes.server(DEFINITION)
    local event = remotes.Play :: RemoteEvent

    local function play(player: Player, sfxName: string)
        if spec.Sfx[sfxName] == nil then
            return
        end
        -- A player who is already gone cannot be sent a sound.
        if player.Parent == nil then
            return
        end
        event:FireClient(player, sfxName)
    end

    for _, hook in ipairs(spec.Hooks) do
        local capability = ctx.get(hook.Capability)
        local signal = capability and capability[hook.Signal]
        if signal == nil then
            log:warn(`Audio: no {hook.Capability}.{hook.Signal} to hook a sound to, skipping it`)
        else
            signal:connect(function(player: Player)
                play(player, hook.Sfx)
            end)
        end
    end

    if spec.Ambient == nil and next(spec.Sfx) == nil then
        log:warn("Audio: this game declares no sounds, so it will be silent")
    end

    return { spec = spec, play = play }
end

return Audio
```

- [ ] **Step 2: Write the client part** — create `Audio/client/init.lua`:

```lua
--!strict
-- Audio (client): owns the sound groups, the ambient loop and the SFX. It decides
-- nothing; it plays what the server says and what the config declares.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Mix = require(ReplicatedStorage.Framework.Capabilities.Audio.Mix)

local Audio = { Id = "Audio" }
local DEFINITION = { Folder = "Audio", Events = { "Play" }, Functions = {} }

local function group(name: string, parent: Instance): SoundGroup
    local existing = parent:FindFirstChild(name)
    if existing and existing:IsA("SoundGroup") then
        return existing
    end
    local created = Instance.new("SoundGroup")
    created.Name = name
    created.Parent = parent
    return created
end

local function newSound(spec: Mix.Sound, parent: Instance): Sound
    local sound = Instance.new("Sound")
    sound.Name = spec.SoundId
    sound.SoundId = spec.SoundId
    sound.Volume = spec.Volume
    sound.PlaybackSpeed = spec.Pitch
    sound.Looped = spec.Looped
    sound.Parent = parent
    return sound
end

function Audio.Init(ctx: any): any
    local spec = Mix.normalise(ctx.Config)
    local remotes = ctx.Remotes.client(DEFINITION)
    local event = remotes.Play :: RemoteEvent

    local groups = group("Audio", SoundService)
    local ambientGroup = group("Ambient", groups)
    local sfxGroup = group("Sfx", groups)

    if spec.Ambient then
        local ambient = newSound(spec.Ambient, ambientGroup)
        ambient.PlayOnRemove = false
        ambient:Play()
    end

    local function play(name: string)
        local configured = spec.Sfx[name]
        if not configured then
            return
        end
        local sound = newSound(configured, sfxGroup)
        sound:Play()
        sound.Ended:Once(function()
            sound:Destroy()
        end)
    end

    event.OnClientEvent:Connect(play)

    return { play = play, spec = spec }
end

return Audio
```

- [ ] **Step 3: Run the gate** (read its **exit code**) and commit —
  `git add src/framework/capabilities/Audio && git commit -m "feat(audio): play the ambient loop and the hooked sfx"`

---

### Task 3: Compose it in Orb Rush, document it, and refresh the project

**Files:** modify `src/games/orb-rush/shared/Game.lua`, `scripts/verify.sh`, `docs/guides/how-to-create-a-game.md`,
`docs/guides/how-to-publish.md`, `MODULES.md`, `docs/plans/README.md`, `CHANGELOG.md`.

- [ ] **Step 1: Compose it, with the catalogue left empty** — add `"Audio"` to the capability list and:

```lua
        -- No sounds yet: the framework never uploads audio (that costs Robux), so the
        -- ids come from Roblox's free catalogue. Shape once you pick them:
        --   Ambient = { SoundId = "rbxassetid://0000000000", Volume = 0.35 },
        --   Sfx = { Collect = { SoundId = "rbxassetid://0000000000", Volume = 0.6 } },
        --   Hooks = { { Capability = "Collectables", Signal = "collected", Sfx = "Collect" } },
        Audio = {},
```

- [ ] **Step 2: Refresh the game's project** — `scripts/new-game.sh --refresh OrbRush` (the manifest now
  declares `Audio`, so it must be mapped or the boot dies — this is what the generator is for).
- [ ] **Step 3: Build it and check the place's structure** — `rojo build projects/orb-rush.project.json` and
  `node --test tests/scripts/place-structure.spec.mjs` (the structural check derives the capability list from
  the manifest, so it fails if step 2 was forgotten).
- [ ] **Step 4: Add the pure tree to the analyser gate** in `scripts/verify.sh`.
- [ ] **Step 5: Document where the ids come from** — in `docs/guides/how-to-create-a-game.md` (a game gets an
  ambient loop and SFX by filling `Audio`, and where to find free audio) and in
  `docs/guides/how-to-publish.md` (why the framework never uploads audio: it costs Robux).
- [ ] **Step 6: Run the gate, update the index and commit** —
  `./scripts/verify.sh`, then `git add -A && git commit -m "feat(orb-rush): compose the audio capability"`

---

## Self-Review

**Spec coverage:** §6 (`Audio`), hard rule 10 (the framework references catalog ids and never uploads audio),
§5.1 (the hooks resolve lazily and a missing capability is a log line, not a crash). The catalogue ships empty
on purpose: inventing asset ids would be inventing content.

**Placeholder scan:** no TBD/TODO. The `rbxassetid://0000000000` strings in the manifest comment are a
**shape**, not a value, and the comment says so; the real ids are the human's to pick, and the pure part
rejects anything that is not an id.

**Type consistency:** `Mix.Spec`/`Mix.Sound`/`Mix.Hook` are what both realm parts consume; the server fires
the same `Sfx` names the client looks up; the remote definition (`Folder = "Audio"`, event `Play`) matches
between the two halves, which is the only contract they share.

**Review Focus:** a bad `SoundId` and an out-of-range volume (Task 1), an uncomposed hook and an empty
catalogue (Task 2), and a signal for a player who has left (Task 2).
