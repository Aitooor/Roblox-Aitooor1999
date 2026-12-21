--!strict
-- Viewport3D: reusable auto-framed ViewportFrame with gentle spin for 3D models.

local RunService = game:GetService("RunService")

local Viewport3D = {}

function Viewport3D.create(
    parent: Instance,
    size: UDim2,
    position: UDim2,
    template: Instance?,
    spinSpeed: number?
): ViewportFrame
    local vp = Instance.new("ViewportFrame")
    vp.Name = "Viewport3D"
    vp.Size = size
    vp.Position = position
    vp.BackgroundTransparency = 1
    vp.Ambient = Color3.fromRGB(210, 210, 235)
    vp.LightColor = Color3.fromRGB(255, 248, 225)
    vp.LightDirection = Vector3.new(-1, -1.2, -1)
    vp.Parent = parent

    if not template then
        return vp
    end

    local clone = template:Clone()
    for _, d in clone:GetDescendants() do
        if d:IsA("Script") or d:IsA("LocalScript") then
            d:Destroy()
        end
    end
    clone.Parent = vp

    local cam = Instance.new("Camera")
    cam.FieldOfView = 38
    cam.Parent = vp
    vp.CurrentCamera = cam

    local center = Vector3.zero
    local radius = 2.5
    if clone:IsA("Model") then
        local cf, bbSize = clone:GetBoundingBox()
        center = cf.Position
        radius = math.max(bbSize.X, bbSize.Y, bbSize.Z) * 0.5
    elseif clone:IsA("BasePart") then
        center = clone.Position
        radius = math.max(clone.Size.X, clone.Size.Y, clone.Size.Z) * 0.5
    end

    local dist = math.max(radius * 2.65, 2.2)
    local angle = 0.45
    local speed = spinSpeed or 0.9
    cam.CFrame =
        CFrame.lookAt(center + Vector3.new(math.sin(angle) * dist, radius * 0.45, math.cos(angle) * dist), center)

    local conn: RBXScriptConnection? = nil
    conn = RunService.Heartbeat:Connect(function(dt)
        if not vp.Parent then
            if conn then
                conn:Disconnect()
            end
            return
        end
        angle += dt * speed
        local eye = center + Vector3.new(math.sin(angle) * dist, radius * 0.42, math.cos(angle) * dist)
        cam.CFrame = CFrame.lookAt(eye, center)
    end)

    return vp
end

return Viewport3D
