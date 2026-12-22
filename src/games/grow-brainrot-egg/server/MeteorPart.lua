--!strict
-- Spawns a vibrant faceted cube3D crystal cluster meteor on a player's plot.

local Debris = game:GetService("Debris")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local function addLabel(part: BasePart, mut: any, color: Color3)
    local gui = Instance.new("BillboardGui")
    gui.Size, gui.StudsOffset, gui.MaxDistance = UDim2.fromOffset(118, 30), Vector3.new(0, 4.2, 0), 40
    gui.Parent = part
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), Color3.fromRGB(16, 14, 42), 0.12
    lbl.TextColor3, lbl.Font, lbl.TextScaled = color, Enum.Font.GothamBlack, true
    lbl.Text, lbl.Parent = string.upper(tostring(mut.id)) .. " x" .. tostring(mut.mult), gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius, corner.Parent = UDim.new(0, 8), lbl
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color, stroke.Thickness, stroke.Parent = color, 1.5, lbl
end

return function(plot: any, name: string, i: number, mut: any): Part
    local color = Color3.fromRGB(mut.color[1], mut.color[2], mut.color[3])
    local part = Instance.new("Part")
    part.Name, part.Shape, part.Size = name, Enum.PartType.Ball, Vector3.new(4.2, 4.2, 4.2)
    local landing = plot.meteorZone + Vector3.new((i - 2) * 5.2, 1.4, math.sin(i * 1.4) * 4)
    part.Position, part.Anchored, part.CanCollide = landing + Vector3.new(0, 26, 0), true, false
    part.Material, part.Color = Enum.Material.SmoothPlastic, color
    part:SetAttribute("MutationId", mut.id)
    part:SetAttribute("IsMeteor", true)

    local palette = ServerStorage:FindFirstChild("MapPalette")
    local tpl = if palette then palette:FindFirstChild("FloatingCrystal") else nil
    if tpl and tpl:IsA("Model") then
        part.Transparency = 1
        local cluster = Instance.new("Model")
        cluster.Name = "PlotCrystal"
        for k = 1, 3 do
            local s = tpl:Clone()
            pcall(function()
                s:ScaleTo(if k == 1 then 1.15 else 0.8)
            end)
            for _, d in ipairs(s:GetDescendants()) do
                if d:IsA("BasePart") then
                    d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
                    d.Color = Color3.new(1, 1, 1):Lerp(color, 0.78)
                end
            end
            local ang = (k - 1) * (math.pi * 2 / 3)
            local off = if k == 1 then Vector3.zero else Vector3.new(math.cos(ang) * 0.9, -0.25, math.sin(ang) * 0.9)
            s:PivotTo(part.CFrame * CFrame.new(off) * CFrame.Angles(0.2 * (k - 1), ang, 0.14))
            s.Parent = cluster
        end
        local hl = Instance.new("Highlight")
        hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.Parent = color, Color3.new(1, 1, 1), 0.55, cluster
        cluster.Parent = part
    end

    local light = Instance.new("PointLight")
    light.Color, light.Brightness, light.Range, light.Parent = color, 0.35, 7, part
    addLabel(part, mut, color)
    part.Parent = plot.folder
    TweenService:Create(part, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        CFrame = CFrame.new(landing),
    }):Play()
    Debris:AddItem(Instance.new("Attachment"), 0.01)
    return part
end
