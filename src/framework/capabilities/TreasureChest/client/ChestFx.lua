--!strict
-- Procedural chest suspense shake, rarity light pillar beam, and burst particles.

local ChestFxParts = require(script.Parent.ChestFxParts)

export type FxPlayer = { play: (payload: any) -> (), destroy: () -> () }

local ChestFx = {}

function ChestFx.new(): FxPlayer
    local active: { [Instance]: boolean } = {}
    local alive = true

    local function play(payload: any)
        local origin = ChestFxParts.resolveOrigin()
        if not alive or not origin then
            return
        end
        local c = if type(payload) == "table" then payload.Color else nil
        local color = if type(c) == "table" and #c >= 3
            then Color3.fromRGB(c[1], c[2], c[3])
            else Color3.fromRGB(255, 200, 70)
        local height = if type(payload) == "table" and type(payload.BeamHeight) == "number"
            then payload.BeamHeight
            else 16
        local chest = ChestFxParts.makePart(
            active,
            "TreasureChestFx",
            Vector3.new(2.6, 1.8, 2.0),
            Color3.fromRGB(145, 92, 48),
            Enum.Material.WoodPlanks,
            1.4
        )
        chest.CFrame = CFrame.new(origin + Vector3.new(0, 0.9, 0))

        task.spawn(function()
            local base = chest.CFrame
            for step = 1, 10 do
                if not alive or not chest.Parent then
                    return
                end
                local amp = step * 0.035 * (if step % 2 == 0 then 1 else -1)
                chest.CFrame = base * CFrame.new(amp, 0, 0) * CFrame.Angles(0, 0, amp * 0.7)
                task.wait(0.04)
            end
            if alive and chest.Parent then
                chest.CFrame = base
                ChestFxParts.spawnBeamAndBurst(active, origin, color, height)
                ChestFxParts.tween(chest, 0.45, { Transparency = 1 })
            end
        end)
    end

    local function destroy()
        alive = false
        for inst in pairs(active) do
            if inst.Parent then
                inst:Destroy()
            end
        end
        table.clear(active)
    end

    return { play = play, destroy = destroy }
end

return ChestFx
