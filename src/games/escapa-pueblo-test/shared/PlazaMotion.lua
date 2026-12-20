--!strict
local frame, rotate = CFrame.new, CFrame.Angles
local function mayor(parent: Instance)
    local model = Instance.new("Model")
    model.Name = "Mayor67"
    local base = frame(6, 3.25, 39) * rotate(0, 0.62, 0)
    local function part(size: Vector3, hex: string, cf: CFrame): Part
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
        p.Size, p.Color, p.CFrame = size, Color3.fromHex(hex), base * cf
        p.Parent = model
        return p
    end
    local v = Vector3.new
    local gold, navy = "ffc949", "21264a"
    part(v(2, 2, 1), navy, frame())
    part(v(0.38, 2.46, 0.1), gold, rotate(0, 0, 0.72) * frame(0, 0, -0.54))
    part(v(1.65, 1.22, 1.22), "ffca94", frame(0, 1.6, 0))
    part(v(2.38, 0.15, 1.8), navy, frame(0, 2.23, 0))
    part(v(1.66, 0.94, 1.4), navy, frame(0, 2.7, 0))
    part(v(1.7, 0.19, 1.43), gold, frame(0, 2.45, 0))
    local arms = {}
    for _, side in { -1, 1 } do
        part(v(0.92, 2, 1), "242437", frame(side * 0.52, -2, 0))
        part(v(0.16, 0.22, 0.1), "18142a", frame(side * 0.32, 1.7, -0.62))
        part(v(0.52, 0.15, 0.12), "603832", frame(side * 0.22, 1.36, -0.63) * rotate(0, 0, -side * 0.2))
        arms[side] = { part(v(0.8, 1.5, 0.82), navy, frame()), part(v(0.84, 0.55, 0.84), "ffca94", frame()) }
    end
    model.Parent = parent
    return function(t: number)
        for side, arm in arms do
            local lift = side * math.sin(t * 8.4)
            local shoulder = base * frame(side * 1.44, 0.64, 0) * rotate(1.44 + 0.49 * lift, 0, side * 0.27)
            arm[1].CFrame = shoulder * frame(0, -0.73, 0)
            arm[2].CFrame = shoulder * frame(0, -1.72, 0)
        end
    end
end

return function(state: Instance)
    local town = workspace:WaitForChild("Pueblo")
    local current: Instance? = nil
    local poses: { [Model]: CFrame } = {}
    local dance: ((number) -> ())? = nil
    game:GetService("RunService").RenderStepped:Connect(function()
        local fair = town:FindFirstChild("Feria")
        if not fair or state:GetAttribute("Fase") ~= "Plaza" then
            return
        end
        if current ~= fair then
            current = fair
            table.clear(poses)
            dance = mayor(fair)
            for _, item in fair:GetChildren() do
                if
                    item:IsA("Model")
                    and (
                        tonumber(item.Name)
                        or table.find({ "Alas", "Zorro", "Buho", "Rey", "Corona", "Alfombra" }, item.Name)
                    )
                then
                    poses[item] = item:GetPivot()
                end
            end
        end
        local t = os.clock()
        if dance then
            dance(t)
        end
        for model, origin in poses do
            local beat = t * 2 + origin.X
            model:PivotTo(
                origin
                    * frame(0, 0.19 * math.sin(beat), 0)
                    * rotate(0, 0.24 * math.sin(beat * 0.6), 0.045 * math.cos(beat))
            )
        end
    end)
end
