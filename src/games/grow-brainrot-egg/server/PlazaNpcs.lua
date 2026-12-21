--!strict
-- Animated R15 shopkeeper NPCs anchored at MapAnchors.Npc_* (nearby-only signs, MaxDistance=26).
local RS, RunService, WS =
    game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("Workspace")
local PlazaNpcs = {}
local v, rgb = Vector3.new, Color3.fromRGB
local idleConn: RBXScriptConnection? = nil
local SPOTS = {
    {
        id = "1",
        name = "NpcTools",
        anchor = "Npc_1",
        x = -37,
        z = -15,
        text = "\u{00A1}MEJORAR!",
        color = rgb(82, 232, 255),
    },
    {
        id = "2",
        name = "NpcEggs",
        anchor = "Npc_2",
        x = 34,
        z = -8,
        text = "\u{00A1}HUEVOS!",
        color = rgb(82, 255, 168),
    },
    {
        id = "3",
        name = "NpcWheel",
        anchor = "Npc_3",
        x = -30,
        z = 32,
        text = "\u{00A1}RULETA!",
        color = rgb(255, 206, 56),
    },
    {
        id = "4",
        name = "NpcAvatars",
        anchor = "Npc_4",
        x = -37,
        z = -1,
        text = "\u{00A1}SKINS!",
        color = rgb(255, 96, 198),
    },
    {
        id = "5",
        name = "NpcRebirth",
        anchor = "Npc_5",
        x = -37,
        z = 27,
        text = "\u{00A1}RENACER!",
        color = rgb(188, 112, 255),
    },
    {
        id = "6",
        name = "NpcFuse",
        anchor = "Npc_6",
        x = -37,
        z = 13,
        text = "\u{00A1}FUSI\u{00D3}N x3!",
        color = rgb(255, 196, 64),
    },
}

local function anchorPos(spot: any): Vector3
    local anchors = WS:FindFirstChild("MapAnchors")
    local mk = if anchors then anchors:FindFirstChild(spot.anchor) else nil
    if mk and mk:IsA("BasePart") then
        return mk.Position + v(0, 3.0, 0)
    end
    local rp = RaycastParams.new()
    rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { WS.Terrain }
    local hit = WS:Raycast(v(spot.x, 60, spot.z), v(0, -120, 0), rp)
    return v(spot.x, (if hit then hit.Position.Y else 5.85) + 3.0, spot.z)
end

local function addGreeting(npc: Model, text: string, color: Color3)
    local head = npc:FindFirstChild("Head") or npc:FindFirstChild("HumanoidRootPart")
    if not (head and head:IsA("BasePart")) then
        return
    end
    local gui = Instance.new("BillboardGui")
    gui.Size, gui.StudsOffset, gui.MaxDistance, gui.Parent = UDim2.fromScale(4.6, 1.1), v(0, 3.2, 0), 26, head
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), rgb(18, 14, 48), 0.08
    lbl.TextColor3, lbl.Font, lbl.TextScaled, lbl.Text, lbl.Parent = color, Enum.Font.GothamBlack, true, text, gui
    local uc, us = Instance.new("UICorner"), Instance.new("UIStroke")
    uc.CornerRadius, uc.Parent, us.Color, us.Thickness, us.Parent = UDim.new(0, 10), lbl, color, 2, lbl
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
    local pos = anchorPos(spot)
    npc.PrimaryPart, root.Anchored = root, true
    local baseCf = CFrame.lookAt(pos, v(0, pos.Y, 0))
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
