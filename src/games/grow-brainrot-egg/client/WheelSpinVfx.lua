--!strict
-- Client 3D spinning wheel VFX mounted above the Plaza SPIN WHEEL stall.

local RunService, Workspace = game:GetService("RunService"), game:GetService("Workspace")
local WheelSpinVfx, v = {}, Vector3.new
local HEX = { "FFCE38", "FF60C6", "52E8FF", "A85CE8", "52FFA8", "FF8A2A", "E03E56", "62C65C" }

local function makePart(parent: Instance, name: string, size: Vector3, color: Color3): Part
    local p = Instance.new("Part")
    p.Name, p.Size, p.Color, p.Material = name, size, color, Enum.Material.Neon
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Parent = true, false, false, false, parent
    return p
end

local function buildRig(stall: BasePart): (CFrame, { Part }, ParticleEmitter)
    local rig = Instance.new("Folder")
    rig.Name, rig.Parent = "WheelSpinRig", stall
    local center = CFrame.new(stall.Position + v(0, 4.1, 0))
    local hub = makePart(rig, "Hub", v(0.45, 1.3, 1.3), Color3.fromHex("FFE060"))
    hub.Shape, hub.CFrame = Enum.PartType.Cylinder, center * CFrame.Angles(0, math.pi / 2, 0)
    makePart(rig, "Pointer", v(0.45, 0.9, 0.55), Color3.fromHex("FFD700")).CFrame = center * CFrame.new(0, 2.55, 0.15)
    local slices: { Part } = {}
    for i, hex in ipairs(HEX) do
        slices[i] = makePart(rig, "Slice" .. i, v(0.72, 1.9, 0.34), Color3.fromHex(hex))
    end
    local em = Instance.new("ParticleEmitter")
    em.Color, em.Rate = ColorSequence.new(Color3.fromHex("FFE85C"), Color3.fromHex("FFAE2A")), 0
    em.Speed, em.Lifetime = NumberRange.new(6, 14), NumberRange.new(0.45, 0.9)
    em.Size, em.SpreadAngle, em.Parent = NumberSequence.new(0.45, 0), Vector2.new(180, 180), hub
    return center, slices, em
end

function WheelSpinVfx.start(remotes: { [string]: RemoteEvent })
    local lastSpins: number?, spinBoost, emitter = nil, 0, nil :: ParticleEmitter?
    if remotes.StateSync then
        remotes.StateSync.OnClientEvent:Connect(function(state: any)
            local s = if type(state) == "table" then state.freeSpins else nil
            if type(s) == "number" then
                if lastSpins ~= nil and s < lastSpins then
                    spinBoost = 14
                    if emitter then
                        emitter:Emit(28)
                    end
                end
                lastSpins = s
            end
        end)
    end
    local attached, spinAngle = false, 0
    local function tryAttach(world: Instance): boolean
        local stall = if attached then nil else world:FindFirstChild("WHEELStall", true)
        if not (stall and stall:IsA("BasePart")) then
            return attached
        end
        attached = true
        local center, slices, em = buildRig(stall)
        emitter = em
        RunService.RenderStepped:Connect(function(dt: number)
            spinBoost = if stall.Parent then math.max(0, spinBoost - dt * 4.5) else spinBoost
            spinAngle += dt * (0.55 + spinBoost)
            for i, p in ipairs(slices) do
                p.CFrame = center * CFrame.Angles(0, 0, spinAngle + (i - 1) * math.pi / 4) * CFrame.new(0, 1.35, 0)
            end
        end)
        return true
    end
    task.spawn(function()
        local world = Workspace:FindFirstChild("BrainrotWorld") or Workspace:WaitForChild("BrainrotWorld", 20)
        if not world or tryAttach(world) then
            return
        end
        local conn: RBXScriptConnection? = nil
        conn = world.DescendantAdded:Connect(function()
            if tryAttach(world) and conn then
                conn:Disconnect()
            end
        end)
    end)
end

return WheelSpinVfx
