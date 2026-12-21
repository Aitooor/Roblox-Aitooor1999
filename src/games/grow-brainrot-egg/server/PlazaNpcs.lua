--!strict
-- Animated R15 shopkeeper NPCs standing beside each Plaza station with greeting signs.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PlazaNpcs = {}
local v, rgb = Vector3.new, Color3.fromRGB
local idleConn: RBXScriptConnection? = nil

local SPOTS = {
    { id = "1", name = "NpcTools", pos = v(-22, 4.2, -21), text = "UPGRADE!", color = rgb(82, 232, 255) },
    { id = "2", name = "NpcEggs", pos = v(22, 4.2, -21), text = "HATCH!", color = rgb(82, 255, 168) },
    { id = "3", name = "NpcWheel", pos = v(-22, 4.2, 21), text = "SPIN!", color = rgb(255, 206, 56) },
    { id = "4", name = "NpcAvatars", pos = v(22, 4.2, 21), text = "SKINS!", color = rgb(255, 96, 198) },
    { id = "5", name = "NpcRebirth", pos = v(6.5, 4.2, 35), text = "REBIRTH!", color = rgb(188, 112, 255) },
    { id = "6", name = "NpcFuse", pos = v(-6.5, 4.2, -35), text = "FUSE x3!", color = rgb(255, 196, 64) },
}

local function addGreeting(npc: Model, text: string, color: Color3)
    local head = npc:FindFirstChild("Head") or npc:FindFirstChild("HumanoidRootPart")
    if not (head and head:IsA("BasePart")) then
        return
    end
    local gui = Instance.new("BillboardGui")
    gui.Size, gui.StudsOffset, gui.MaxDistance, gui.Parent = UDim2.fromScale(5.2, 1.2), v(0, 3.4, 0), 40, head
    local lbl = Instance.new("TextLabel")
    lbl.Size, lbl.BackgroundColor3, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), rgb(18, 14, 48), 0.12
    lbl.TextColor3, lbl.Font, lbl.TextScaled, lbl.Text, lbl.Parent = color, Enum.Font.GothamBlack, true, text, gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius, corner.Parent = UDim.new(0, 8), lbl
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness, stroke.Parent = color, 1.8, lbl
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
        npc:Destroy()
        return nil, nil
    end
    npc.PrimaryPart, root.Anchored = root, true
    local baseCf = CFrame.lookAt(spot.pos, v(0, spot.pos.Y, 0))
    npc:PivotTo(baseCf)
    addGreeting(npc, spot.text, spot.color)
    return npc, baseCf
end

function PlazaNpcs.build(root: Folder)
    if idleConn then
        idleConn:Disconnect()
        idleConn = nil
    end
    local skins = ReplicatedStorage:FindFirstChild("SkinsR15")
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
        for _, item in ipairs(npcs) do
            if item.model.Parent then
                local bob = math.sin(elapsed * 2.2 + item.phase) * 0.14
                local sway = math.sin(elapsed * 1.4 + item.phase) * 0.08
                item.model:PivotTo(item.baseCf * CFrame.new(0, bob, 0) * CFrame.Angles(0, sway, 0))
            end
        end
    end)
end

return PlazaNpcs
