--!strict
-- Animated R15 shopkeeper NPCs anchored at MapAnchors.Npc_* (nearby-only signs, MaxDistance=26).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AnchorUtil = require(script.Parent.AnchorUtil)
local PlazaNpcs = {}
local v, rgb = Vector3.new, Color3.fromRGB
local idleConn: RBXScriptConnection? = nil
local function makeSpot(id: string, name: string, anchor: string, pos: Vector3, text: string, color: Color3)
    return { id = id, name = name, anchor = anchor, pos = pos, text = text, color = color }
end

local SPOTS = {
    makeSpot("1", "NpcTools", "Npc_1", v(-19, 2.2, -30), "¡MEJORAR!", rgb(82, 232, 255)),
    makeSpot("2", "NpcEggs", "Npc_2", v(30, 2.2, -4), "¡HUEVOS!", rgb(82, 255, 168)),
    makeSpot("3", "NpcWheel", "Npc_3", v(-24, 2.2, 24), "¡RULETA!", rgb(255, 206, 56)),
    makeSpot("4", "NpcAvatars", "Npc_4", v(-26, 2.2, -2), "¡SKINS!", rgb(255, 96, 198)),
    makeSpot("5", "NpcRebirth", "Npc_5", v(-24, 2.2, -24), "¡PASE!", rgb(188, 112, 255)),
    makeSpot("6", "NpcFuse", "Npc_6", v(-24, 2.2, 10), "¡FUSIÓN x3!", rgb(255, 196, 64)),
}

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
    for _, d in ipairs(npc:GetDescendants()) do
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
    local pos = AnchorUtil.pos(spot.anchor, spot.pos) + v(0, 3.0, 0)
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
        for _, it in ipairs(npcs) do
            if it.model.Parent then
                it.model:PivotTo(it.baseCf * CFrame.new(0, math.sin(elapsed * 2.2 + it.phase) * 0.14, 0))
            end
        end
    end)
end

return PlazaNpcs
