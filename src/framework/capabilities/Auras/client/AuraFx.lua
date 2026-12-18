--!strict
-- Procedural 3D aura FX: glowing particle emitter, neon base ring, and rarity overhead label.

local AuraFx = {}

export type Controller = { setAura: (aura: any?) -> (), clear: () -> () }

local function attachToRoot(root: BasePart, aura: any): Folder
    local rgb = aura.Color
    local color = if type(rgb) == "table"
        then Color3.fromRGB(rgb.R or 255, rgb.G or 255, rgb.B or 255)
        else Color3.fromRGB(255, 255, 255)
    local folder = Instance.new("Folder")
    folder.Name = "AuraFx"
    local emitter = Instance.new("ParticleEmitter")
    emitter.Color, emitter.LightEmission, emitter.Rate = ColorSequence.new(color), 0.85, 24
    emitter.Lifetime, emitter.Speed = NumberRange.new(0.8, 1.4), NumberRange.new(1.5, 3.5)
    emitter.Size = NumberSequence.new(0.45, 0)
    emitter.Parent = root
    local ring = Instance.new("Part")
    ring.Name, ring.Shape, ring.Material = "AuraRing", Enum.PartType.Cylinder, Enum.Material.Neon
    ring.Color, ring.Size = color, Vector3.new(0.15, 6.5, 6.5)
    ring.CanCollide, ring.Massless = false, true
    ring.CFrame = root.CFrame * CFrame.new(0, -2.7, 0) * CFrame.Angles(0, 0, math.rad(90))
    ring.Parent = folder

    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1 = root, ring
    weld.Parent = ring

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromOffset(180, 42)
    billboard.StudsOffset = Vector3.new(0, 3.8, 0)
    billboard.AlwaysOnTop, billboard.Adornee = true, root
    billboard.Parent = folder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font, label.TextScaled = Enum.Font.GothamBold, true
    label.TextColor3, label.TextStrokeTransparency = color, 0.3
    label.Text = `{aura.Title}\n[{string.upper(tostring(aura.Rarity))} · {aura.Odds}]`
    label.Parent = billboard

    folder.Destroying:Connect(function()
        emitter:Destroy()
    end)
    folder.Parent = root
    return folder
end

function AuraFx.bind(player: Player): Controller
    local activeAura: any? = nil
    local activeFolder: Folder? = nil

    local function clear()
        if activeFolder then
            activeFolder:Destroy()
            activeFolder = nil
        end
    end

    local function apply()
        clear()
        if not activeAura then
            return
        end
        local char = player.Character
        local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
        if root and root:IsA("BasePart") then
            activeFolder = attachToRoot(root, activeAura)
        end
    end

    local charConn = player.CharacterAdded:Connect(function()
        task.defer(apply)
    end)

    return {
        setAura = function(aura: any?)
            activeAura = aura
            apply()
        end,
        clear = function()
            charConn:Disconnect()
            clear()
        end,
    }
end

return AuraFx
