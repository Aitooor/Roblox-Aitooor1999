-- El cerco físico sigue la cara interior del seto. La nieve y las casas pueden
-- cambiar sin abrir huecos. El portón es el único tramo que se desactiva.
local M = {}
local V, C = Vector3.new, CFrame.new
function M.build()
    local folder = Instance.new("Folder")
    folder.Name = "Perímetro"
    local function wall(name, x, z, w, d, low, high)
        low = low or -12
        high = high or 80
        local part = Instance.new("Part")
        part.Name = name
        part.Size = V(w, high - low, d)
        part.CFrame = C(x, (low + high) * 0.5, z)
        part.Anchored = true
        part.CanCollide = true
        part.CanTouch = false
        part.Transparency = 1
        part.CastShadow = false
        part.Parent = folder
        return part
    end
    for _, sign in { -1, 1 } do
        wall("Costado", 91 * sign, 0, 4, 212)
        wall("Norte", 51 * sign, -103, 84, 4)
        wall("Pasillo", 11 * sign, -111, 4, 20)
    end
    wall("Sur", 0, 103.5, 186, 4)
    wall("Tarima", 0, -121, 26, 4)
    wall("Dintel", 0, -103, 18, 4, 10, 80)
    local door = wall("Puerta", 0, -103, 18, 4, -12, 10)
    folder.Parent = workspace
    return door
end

function M.inside(v)
    return math.abs(v.X) <= 89 and v.Z >= -101 and v.Z <= 101.5 and v.Y >= -4 and v.Y < 48
end

-- Solo cuenta cruzar por debajo del arco desde el pueblo tras abrir el portón.
function M.exit(v, prev, open)
    if not open or not prev or prev.Z < -102 or v.Z >= -102 then
        return false
    end
    if math.abs(v.X) >= 9 or v.Y < 0 or v.Y > 10 or v.Z < -119 then
        return false
    end
    local delta = v - prev
    if delta.Magnitude > 18 then
        return false
    end
    local crossing = prev + delta * ((-102 - prev.Z) / delta.Z)
    return math.abs(crossing.X) < 9 and crossing.Y >= 0 and crossing.Y <= 10
end

function M.check(r, d, open)
    local v = r.Position
    -- Only server-admitted contestants can use the arena or forest.
    if (math.abs(v.Z - 950) < 42 and math.abs(v.X) < 42) or (math.abs(v.Z - 1140) < 61 and math.abs(v.X) < 61) then
        local player = game.Players:GetPlayerFromCharacter(r.Parent)
        if player and player:GetAttribute("EnCeredy") then
            d.street = nil
            return
        end
    end
    if d.won then
        if math.abs(v.X) < 9 and v.Z <= -102 and v.Z >= -119 and v.Y >= -4 and v.Y < 48 then
            return
        end
    elseif M.exit(v, d.street, open) then
        return true
    elseif M.inside(v) or (open and math.abs(v.X) < 9 and v.Z >= -102 and v.Z < -101 and v.Y >= 0 and v.Y < 10) then
        d.street = v
        if math.abs(v.X) < 85 and math.abs(v.Z) < 96 and v.Y >= 1 and v.Y < 9 then
            d.returnPoint = v
        end
        return
    end
    -- Si la física atraviesa el cerco, recuperar sin sumar una victoria o dar escudo.
    local target = d.won and V(0, 4, -112) or d.returnPoint or V(0, 4, 32)
    r.AssemblyLinearVelocity = V(0, 0, 0)
    r.AssemblyAngularVelocity = V(0, 0, 0)
    r.CFrame = C(target + V(0, 0.45, 0)) * r.CFrame.Rotation
    d.street = nil
    d.lastFoot = nil
    return false
end
return M
