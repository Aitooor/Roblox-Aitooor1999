--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Patterns = require(game.ReplicatedStorage.Games.GrowBrainrotEgg.MeteorPatterns)

return function(gui: ScreenGui)
    local warningLabel = Instance.new("TextLabel")
    warningLabel.Name, warningLabel.Size = "BossWarning", UDim2.fromOffset(320, 32)
    warningLabel.AnchorPoint, warningLabel.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 146)
    warningLabel.BackgroundColor3, warningLabel.TextColor3 = Color3.fromRGB(105, 28, 57), Color3.new(1, 1, 1)
    warningLabel.Font, warningLabel.TextSize, warningLabel.Visible = Enum.Font.GothamBold, 15, false
    warningLabel.Parent = gui
    Instance.new("UICorner", warningLabel).CornerRadius = UDim.new(0, 9)
    local marker = Instance.new("BillboardGui")
    marker.Name, marker.Size, marker.StudsOffset = "PatternHint", UDim2.fromOffset(168, 28), Vector3.new(0, 5.5, 0)
    marker.AlwaysOnTop, marker.MaxDistance = true, 28
    local label = Instance.new("TextLabel")
    label.Size, label.BackgroundColor3, label.TextColor3 =
        UDim2.fromScale(1, 1), Color3.fromRGB(28, 20, 56), Color3.new(1, 1, 1)
    label.Font, label.TextSize, label.Parent = Enum.Font.GothamBold, 13, marker
    Instance.new("UICorner", label).CornerRadius = UDim.new(0, 8)
    local visuals = Instance.new("Folder")
    visuals.Name, visuals.Parent = "LocalBossWarnings", workspace
    local lastKey = ""
    local function ring(center: Vector3, outer: boolean)
        visuals:ClearAllChildren()
        local function segment(size: Vector3, cf: CFrame, shape: Enum.PartType)
            local p = Instance.new("Part")
            p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
            p.Shape, p.Size, p.CFrame = shape, size, cf
            p.Color, p.Material, p.Transparency = Color3.fromRGB(255, 75, 110), Enum.Material.Neon, 0.58
            p.Parent = visuals
        end
        if not outer then
            segment(
                Vector3.new(0.08, 20, 20),
                CFrame.new(center) * CFrame.Angles(0, 0, math.pi / 2),
                Enum.PartType.Cylinder
            )
        else
            for i = 1, 24 do
                local cf = CFrame.new(center) * CFrame.Angles(0, i * math.pi / 12, 0) * CFrame.new(0, 0, 16.5)
                segment(Vector3.new(4.4, 0.08, 13), cf, Enum.PartType.Block)
            end
        end
    end
    local elapsed = 0
    RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.2 then
            return
        end
        elapsed = 0
        local char = Players.LocalPlayer.Character
        local root = char and char.PrimaryPart
        if not root then
            marker.Parent = nil
            visuals:ClearAllChildren()
            lastKey = ""
            return
        end
        local world = workspace:FindFirstChild("BrainrotWorld")
        local folder = world and world:FindFirstChild("MeadowMeteors")
        local nearest, dist = nil, 28
        if folder then
            for _, p in folder:GetChildren() do
                if p:IsA("BasePart") and p:GetAttribute("PatternEpoch") then
                    local d = (p.Position - root.Position).Magnitude
                    if d < dist then
                        nearest, dist = p, d
                    end
                end
            end
        end
        if nearest then
            local phase, seconds = Patterns.window(
                workspace:GetServerTimeNow(),
                nearest:GetAttribute("PatternEpoch"),
                nearest:GetAttribute("ZoneMult") == 3
            )
            local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
            local names = if es
                then {
                    precision = "GRIETA • PRECISIÓN",
                    covered = "CUBIERTO",
                    open = "CRISTAL ABIERTO",
                    normal = "PREPARANDO GRIETA",
                }
                else {
                    precision = "PRECISION",
                    covered = "COVERED",
                    open = "CRYSTAL OPEN",
                    normal = "CRACK CHARGING",
                }
            label.Text = names[phase] .. " · " .. tostring(math.ceil(seconds)) .. "s"
            label.TextColor3 = if phase == "precision" or phase == "open"
                then Color3.fromRGB(108, 255, 185)
                else Color3.new(1, 1, 1)
            marker.Adornee, marker.Parent = nearest, workspace
        else
            marker.Parent = nil
        end
        local boss = workspace:FindFirstChild("MegaMeteorBoss")
        local key = ""
        if
            boss
            and boss:IsA("BasePart")
            and boss:GetAttribute("PulseEpoch")
            and (root.Position - boss.Position).Magnitude < 45
        then
            local cycle, warning, outer, seconds = Patterns.pulse(
                workspace:GetServerTimeNow(),
                boss:GetAttribute("PulseEpoch"),
                boss:GetAttribute("BossPhase") or 1
            )
            if warning then
                local es = game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
                warningLabel.Text = (
                    if es
                        then (if outer then "EVITA EL BORDE" else "SAL DEL CENTRO")
                        else (if outer then "AVOID OUTER RING" else "LEAVE CENTER")
                )
                    .. " · "
                    .. tostring(math.ceil(seconds))
                    .. "s"
                key = tostring(cycle) .. tostring(outer)
                if key ~= lastKey then
                    ring(boss.Position - Vector3.new(0, 8, 0), outer)
                end
            end
        end
        warningLabel.Visible = key ~= "" and gui:GetAttribute("HudHidden") ~= true
        if key == "" and lastKey ~= "" then
            visuals:ClearAllChildren()
        end
        lastKey = key
    end)
end
