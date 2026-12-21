--!strict
-- Animated R15 shopkeeper NPCs grounded on Terrain with crisp Spanish greeting signs.
local RS, RunService, WS =
    game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("Workspace")
local PlazaNpcs = {}
local v, rgb = Vector3.new, Color3.fromRGB
local idleConn: RBXScriptConnection? = nil
local SPOTS = {
    { id = "1", name = "NpcTools", x = -22, z = 4, text = "\u{00A1}MEJORAR!", color = rgb(82, 232, 255) },
    { id = "2", name = "NpcEggs", x = 26, z = -14, text = "\u{00A1}HUEVOS!", color = rgb(82, 255, 168) },
    { id = "3", name = "NpcWheel", x = -21, z = 14, text = "\u{00A1}RULETA!", color = rgb(255, 206, 56) },
    { id = "4", name = "NpcAvatars", x = 26, z = 12, text = "\u{00A1}SKINS!", color = rgb(255, 96, 198) },
    { id = "5", name = "NpcRebirth", x = 6, z = -26, text = "\u{00A1}RENACER!", color = rgb(188, 112, 255) },
    { id = "6", name = "NpcFuse", x = -22, z = -10, text = "\u{00A1}FUSI\u{00D3}N x3!", color = rgb(255, 196, 64) },
}

local function groundY(x: number, z: number, fallback: number): number
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { WS.Terrain }
    local hit = WS:Raycast(v(x, 60, z), v(0, -120, 0), rp)
    return if hit then hit.Position.Y else fallback
end

local function addGreeting(npc: Model, text: string, color: Color3)
    local head = npc:FindFirstChild("Head") or npc:FindFirstChild("HumanoidRootPart")
    if not (head and head:IsA("BasePart")) then
        return
    end
    local gui = Instance.new("BillboardGui")
    gui.Size, gui.StudsOffset, gui.MaxDistance, gui.Parent = UDim2.fromScale(5.4, 1.25), v(0, 3.3, 0), 42, head
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), rgb(18, 14, 48), 0.08
    lbl.TextColor3, lbl.Font, lbl.TextScaled, lbl.Text, lbl.Parent = color, Enum.Font.GothamBlack, true, text, gui
    local uc, us = Instance.new("UICorner"), Instance.new("UIStroke")
    uc.CornerRadius, uc.Parent, us.Color, us.Thickness, us.Parent = UDim.new(0, 10), lbl, color, 2.2, lbl
end

local function prepareNpc(src: Model, spot: any): (Model?, CFrame?)
    local npc = src:Clone()
    npc.Name = spot.name
    for _, d in npc:GetDescendants() do
        if d:IsA("LuaSourceContainer") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.CanCollide, d.CanTouch, d.CanQuery = false, false, false
        end
    end
    local hum = npc:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
    local root = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
    if not (root and root:IsA("BasePart")) then
        return npc:Destroy(), nil
    end
    local y = groundY(spot.x, spot.z, 5.85) + 3.0
    npc.PrimaryPart, root.Anchored = root, true
    local baseCf = CFrame.lookAt(v(spot.x, y, spot.z), v(0, y, 0))
    npc:PivotTo(baseCf)
    addGreeting(npc, spot.text, spot.color)
    return npc, baseCf
end

function PlazaNpcs.build(root: Folder)
    if idleConn then
        idleConn:Disconnect()
        idleConn = nil
    end
    local skins = RS:FindFirstChild("SkinsR15")
    if not skins then
        return
    end
    local npcs: { { model: Model, baseCf: CFrame, phase: number } } = {}
    for i, spot in ipairs(SPOTS) do
        local src = skins:FindFirstChild(spot.id)
        if src and src:IsA("Model") then
            local npc, baseCf = prepareNpc(src, spot)
            if npc and baseCf then
                npc.Parent = root
                table.insert(npcs, { model = npc, baseCf = baseCf, phase = i * 1.1 })
            end
        end
    end
    if #npcs == 0 then
        return
    end
    local elapsed = 0
    idleConn = RunService.Heartbeat:Connect(function(dt: number)
        elapsed += dt
        for _, it in ipairs(npcs) do
            if it.model.Parent then
                it.model:PivotTo(it.baseCf * CFrame.new(0, math.sin(elapsed * 2.2 + it.phase) * 0.14, 0))
            end
        end
    end)
end

return PlazaNpcs
