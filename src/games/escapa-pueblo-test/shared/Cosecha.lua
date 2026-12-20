-- El servidor solo mueve la referencia de ruta. Cada cliente anima las piezas visibles.
local C, R = CFrame.new, CFrame.Angles
local Run = game:GetService("RunService")
local arms = { Manga = true, Mano = true, Paja = true, ["Puño"] = true }
local legs = { ["Pantalón"] = true, Bota = true }
return function(world, echo)
    local actors = {}
    local function rig(m)
        if not m.Name:find("Cosechador") then
            return
        end
        local anchor = m:WaitForChild("Ruta", 6)
        if not anchor or m.Parent ~= world then
            return
        end
        local scale = m:GetAttribute("Escala") or 1.5
        local origin = m:GetPivot()
        local groups = {
            body = {},
            head = {},
            left = {},
            right = {},
            leg1 = {},
            leg2 = {},
            claw1 = {},
            claw2 = {},
            boot1 = {},
            boot2 = {},
        }
        for _, part in m:GetChildren() do
            if not part:IsA("BasePart") or part == anchor then
                continue
            end
            local cf = origin:ToObjectSpace(part.CFrame)
            local side = cf.X < 0
            local group = arms[part.Name] and (side and "left" or "right")
                or legs[part.Name] and (side and "leg1" or "leg2")
                or "body"
            if cf.Y > 4.12 * scale then
                group = "head"
            elseif arms[part.Name] and part.Name ~= "Manga" or part.Name == "Antebrazo" then
                group = side and "claw1" or "claw2"
            elseif part.Name == "Bota" or part.Name == "Canilla" then
                group = side and "boot1" or "boot2"
            end
            table.insert(groups[group], { part, cf })
        end
        echo.attach(m, anchor)
        actors[m] = { anchor = anchor, groups = groups, s = scale, pose = anchor.CFrame, t = 0, speed = 0, lean = 0 }
    end
    world.ChildAdded:Connect(function(m)
        task.defer(rig, m)
    end)
    world.ChildRemoved:Connect(function(m)
        actors[m] = nil
    end)
    for _, m in world:GetChildren() do
        task.spawn(rig, m)
    end
    Run.RenderStepped:Connect(function(dt)
        local parts, frames = {}, {}
        for m, a in actors do
            if m.Parent ~= world then
                actors[m] = nil
                continue
            end
            local target = a.anchor.CFrame
            local distance = (workspace.CurrentCamera.CFrame.Position - target.Position).Magnitude
            if distance > 210 then
                continue
            end
            local old = a.pose.Position
            a.pose = a.pose:Lerp(target, 1 - math.exp(-dt * 26))
            local shift = a.pose.Position - old
            local travel = math.min(Vector3.new(shift.X, 0, shift.Z).Magnitude, 22 * dt)
            local s = a.s
            local before = math.floor(a.t / math.pi)
            a.t += travel * math.pi / ((m:GetAttribute("Carrera") and 2.21 or 2.68) * s)
            if before ~= math.floor(a.t / math.pi) then
                echo.step(m, before % 2)
            end
            a.speed += (math.clamp(travel / math.max(dt * 9, 0.01), 0, 1) - a.speed) * math.min(1, dt * 10)
            local hunt = m:GetAttribute("Conducta") == "Caza"
            a.lean += ((hunt and 1 or 0) - a.lean) * math.min(1, dt * 5)
            local t = os.clock()
            local wave = math.cos(a.t) * a.speed
            local lift = math.sin(a.t) * a.speed
            local function pivot(x, y, z, pitch, yaw, roll)
                local center = C(x * s, y * s, z * s)
                return center * R(pitch, yaw, roll) * center:Inverse()
            end
            local breath = math.sin(t * 2.45)
            local reach = a.lean * math.clamp((24 - distance) / 16, 0, 1)
            local hips = a.pose * C(0.09 * wave * s, (0.06 * math.abs(lift) - 0.048 * a.speed) * s, 0)
            local body = hips
                * pivot(0, 2, 0, 0.09 + 0.17 * a.lean + 0.2 * reach + 0.024 * breath, 0.114 * wave, 0.065 * wave)
            local skull = body
                * pivot(
                    0,
                    4.06,
                    0,
                    0.12 + 0.2 * reach + 0.04 * lift,
                    -0.137 * wave + 0.145 * math.sin(t * 1.6),
                    -0.1 * wave + 0.099 * math.sin(t * 1.35)
                )
            local pose = { body = body, head = skull }
            for i, side in { -1, 1 } do
                local arm = body
                    * pivot(
                        side * 1.52,
                        3.94,
                        0,
                        -0.24 - 0.5 * wave * side - 0.83 * reach,
                        0.1 * side,
                        side * (0.1 + 0.12 * reach)
                    )
                pose[i == 1 and "left" or "right"] = arm
                pose["claw" .. i] = arm
                    * pivot(
                        side * 1.54,
                        2.96,
                        0,
                        -0.24 - 0.17 * a.lean - 0.19 * lift * side + 0.14 * reach,
                        0.08 * lift,
                        0
                    )
                local knee = math.max(0, side * lift)
                local thigh = hips
                    * pivot(side * 0.51, 2, 0, 0.61 * wave * side - 0.22 * knee, 0.05 * side, side * 0.022)
                pose["leg" .. i] = thigh
                pose["boot" .. i] = thigh * pivot(side * 0.51, 1.05, 0, 0.51 * knee, 0, 0)
            end
            for name, group in a.groups do
                for _, pair in group do
                    table.insert(parts, pair[1])
                    table.insert(frames, pose[name] * pair[2])
                end
            end
        end
        if #parts > 0 then
            workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
        end
    end)
end
