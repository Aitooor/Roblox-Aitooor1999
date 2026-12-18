--!strict
-- Camera shake controller for Vfx client: accumulates active shakes per RenderStepped frame.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Presets = require(ReplicatedStorage.Framework.Capability.Vfx.Presets)

type ShakeEntry = {
    started: number,
    duration: number,
    intensity: number,
    seed: number,
}

export type ShakePlayer = {
    add: (duration: number, intensity: number) -> (),
    step: () -> (),
    clear: () -> (),
}

local Shake = {}

function Shake.new(): ShakePlayer
    local activeShakes: { ShakeEntry } = {}

    local function add(duration: number, intensity: number)
        table.insert(activeShakes, {
            started = os.clock(),
            duration = duration,
            intensity = intensity,
            seed = #activeShakes * 1.7,
        })
    end

    local function step()
        if #activeShakes == 0 then
            return
        end
        local cam = Workspace.CurrentCamera
        if not cam then
            return
        end
        local now = os.clock()
        local totalX = 0
        local totalY = 0
        local remaining: { ShakeEntry } = {}
        for _, entry in ipairs(activeShakes) do
            local elapsed = now - entry.started
            if elapsed < entry.duration then
                local ox, oy = Presets.shakeOffset(elapsed, entry.duration, entry.intensity, entry.seed)
                totalX += ox
                totalY += oy
                table.insert(remaining, entry)
            end
        end
        activeShakes = remaining
        if totalX ~= 0 or totalY ~= 0 then
            cam.CFrame = cam.CFrame * CFrame.new(totalX, totalY, 0)
        end
    end

    local function clear()
        activeShakes = {}
    end

    return {
        add = add,
        step = step,
        clear = clear,
    }
end

return Shake
