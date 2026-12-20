local V, C, R = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromHex
return function(state)
    local town = workspace:WaitForChild("Pueblo")
    local old = {}
    local bulbs = {}
    local shadows = Instance.new("Folder")
    shadows.Name = "Vigías"
    shadows.Parent = workspace
    local function restore()
        shadows:ClearAllChildren()
        for obj, data in old do
            if obj.Parent then
                for k, value in data do
                    obj[k] = value
                end
            end
        end
        old = {}
        bulbs = {}
    end
    local function change(obj, props)
        local data = old[obj] or {}
        old[obj] = data
        for k, value in props do
            if data[k] == nil then
                data[k] = obj[k]
            end
            obj[k] = value
        end
    end
    local function shape(base, off, size, c, eye)
        local b = Instance.new("Part")
        b.Size = size
        b.Anchored = true
        b.CanCollide = false
        b.CanTouch = false
        b.CanQuery = false
        b.CastShadow = false
        b.CFrame = base * off
        b.Color = rgb(c)
        b.Material = eye and Enum.Material.Neon or Enum.Material.SmoothPlastic
        b.Parent = shadows
        return b
    end
    local function changeNight()
        restore()
        if state:GetAttribute("Fase") ~= "Noche" then
            return
        end
        local windows = {}
        for _, o in town:GetDescendants() do
            if o:FindFirstAncestor("Feria") then
                continue
            end
            if o:IsA("PointLight") then
                local lamp = o.Parent.Name == "Lumbre" or o.Parent.Name == "Farol"
                change(
                    o,
                    { Brightness = o.Brightness * (lamp and 0.54 or 0.22), Color = rgb(lamp and "a5c1ff" or "b698cd") }
                )
                if lamp then
                    table.insert(bulbs, o)
                end
            elseif o:IsA("SurfaceGui") and (o:FindFirstAncestor("Festival") or o.Parent.Name == "Número") then
                change(o, { Enabled = false })
            elseif o:IsA("BasePart") and o.Material == Enum.Material.Neon then
                local name = o.Name
                if name == "Vidrio" then
                    change(o, { Color = rgb("192238"), Material = Enum.Material.SmoothPlastic })
                    if o.Position.Y > 12 and o.Position.Z > o.Parent.Entrada.Position.Z then
                        table.insert(windows, o)
                    end
                elseif
                    name == "Guirnalda"
                    or name == "Esfera"
                    or name == "Umbral"
                    or name == "Óculo"
                    or name == "Estrella"
                    or name == "Flecha"
                    or name == "Cerradura"
                    or name == "Bombilla"
                then
                    change(o, { Material = Enum.Material.Metal, Color = rgb("343043") })
                elseif name == "Lumbre" then
                    change(o, { Color = rgb("a3c1ef") })
                end
            end
        end
        for i, window in windows do
            if i % 2 == 0 then
                local base = window.CFrame * C(1.35, 0.63, 0.32)
                change(window, { Material = Enum.Material.Neon, Color = rgb("744357") })
                shape(base, C(0, -1.31, 0), V(1.78, 1.68, 0.09), "130e1d")
                shape(base, C(0, 0.19, 0), V(1.45, 1.44, 0.15), "140d18")
                shape(base, C(0, 0.94, 0), V(2.34, 0.18, 0.21), "120c17")
                shape(base, C(0, 1.32, 0), V(1.43, 0.72, 0.16), "120c17")
                for _, x in { -1, 1 } do
                    shape(base, C(0.32 * x, 0.33, 0.108) * R(0, 0, x * 0.21), V(0.24, 0.105, 0.07), "ff6235", true)
                end
            end
        end
    end
    state:GetAttributeChangedSignal("Fase"):Connect(changeNight)
    state:GetAttributeChangedSignal("Apertura"):Connect(function()
        if (state:GetAttribute("Apertura") or 0) > 0 then
            for _, l in bulbs do
                if l.Parent then
                    change(l, { Color = rgb("ff4e39"), Brightness = 1.38 })
                end
            end
        end
    end)
    changeNight()
end
