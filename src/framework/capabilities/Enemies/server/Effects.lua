--!strict
-- Short-lived visual effects: damage popups and death bursts.

local TweenService = game:GetService("TweenService")

local Effects = {}

function Effects.damagePopup(folder: Folder, pos: Vector3, amount: number)
    local anchor = Instance.new("Part")
    anchor.Name = "DmgPopup"
    anchor.Size = Vector3.new(0.2, 0.2, 0.2)
    anchor.Position = pos + Vector3.new(0, 2.8, 0)
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.Transparency = 1
    anchor.Parent = folder

    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(70, 26)
    gui.AlwaysOnTop = true
    gui.Parent = anchor

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = Color3.fromRGB(255, 224, 96)
    label.TextStrokeTransparency = 0.2
    label.Text = `-{math.round(amount)}`
    label.Parent = gui

    local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local goal = { Position = anchor.Position + Vector3.new(0, 2.5, 0) }
    TweenService:Create(anchor, info, goal):Play()
    task.delay(0.48, function()
        anchor:Destroy()
    end)
end

function Effects.deathBurst(folder: Folder, pos: Vector3, sizeScale: number)
    local ring = Instance.new("Part")
    ring.Name = "DeathBurst"
    ring.Shape = Enum.PartType.Cylinder
    ring.Anchored = true
    ring.CanCollide = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(255, 110, 72)
    ring.Transparency = 0.25
    ring.Size = Vector3.new(0.2, 2 * sizeScale, 2 * sizeScale)
    ring.CFrame = CFrame.new(pos.X, 1.2, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
    ring.Parent = folder

    local info = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local goal = { Size = Vector3.new(0.2, 9 * sizeScale, 9 * sizeScale), Transparency = 1 }
    TweenService:Create(ring, info, goal):Play()
    task.delay(0.3, function()
        ring:Destroy()
    end)
end

return Effects
