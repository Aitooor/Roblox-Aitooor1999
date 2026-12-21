--!strict
-- Populates Vitrina_Avatares with naturally posed animated R15 avatars and spins HeroSpinWheel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local AnchorUtil = require(script.Parent.AnchorUtil)

local PlazaAvatarShowcase = {}
local spinConn: RBXScriptConnection? = nil

local function relaxArms(mdl: Model)
    for _, d in ipairs(mdl:GetDescendants()) do
        if d:IsA("Motor6D") then
            if d.Name == "LeftShoulder" then
                d.C0 = d.C0 * CFrame.Angles(0, 0, math.rad(-14))
            elseif d.Name == "RightShoulder" then
                d.C0 = d.C0 * CFrame.Angles(0, 0, math.rad(14))
            elseif d.Name == "LeftElbow" or d.Name == "RightElbow" then
                d.C0 = d.C0 * CFrame.Angles(math.rad(-18), 0, 0)
            end
        end
    end
end

local function placeAvatar(slot: number, src: Model, parent: Folder): (Model?, CFrame?)
    local pos = AnchorUtil.pos("AvatarSlot_" .. tostring(slot), Vector3.new(-34.8, 5.0, -10 + (slot - 1) * 5.5))
    local mdl = src:Clone()
    mdl.Name = "ShowcaseAvatar_" .. tostring(slot)
    for _, d in ipairs(mdl:GetDescendants()) do
        if d:IsA("LuaSourceContainer") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
        end
    end
    local hum = mdl:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
    local root = mdl:FindFirstChild("HumanoidRootPart") or mdl.PrimaryPart
    if not (root and root:IsA("BasePart")) then
        mdl:Destroy()
        return nil, nil
    end
    relaxArms(mdl)
    mdl.PrimaryPart = root
    local baseCf = CFrame.lookAt(pos + Vector3.new(0, 2.0, 0), Vector3.new(0, pos.Y + 2.0, pos.Z))
    mdl:PivotTo(baseCf)
    mdl.Parent = parent
    return mdl, baseCf
end

function PlazaAvatarShowcase.build(root: Folder)
    local skins = ReplicatedStorage:FindFirstChild("SkinsR15")
    local animated: { { mdl: Model, cf: CFrame, phase: number } } = {}
    if skins then
        local folder = Instance.new("Folder")
        folder.Name, folder.Parent = "AvatarShowcase", root
        for slot = 1, 4 do
            local src = skins:FindFirstChild(tostring(slot))
            if src and src:IsA("Model") then
                local mdl, cf = placeAvatar(slot, src, folder)
                if mdl and cf then
                    table.insert(animated, { mdl = mdl, cf = cf, phase = slot * 1.4 })
                end
            end
        end
    end

    if spinConn then
        spinConn:Disconnect()
        spinConn = nil
    end
    local phys = Workspace:FindFirstChild("PhysicalMap")
    local showcases = if phys then phys:FindFirstChild("PlazaShowcases") else nil
    local whStage = if showcases then showcases:FindFirstChild("Puesto_Ruleta") else nil
    local wheel = if whStage then whStage:FindFirstChild("SpinWheel3D") else nil
    local wheelCf = if wheel and wheel:IsA("Model") then wheel:GetPivot() else nil
    local elapsed = 0
    spinConn = RunService.Heartbeat:Connect(function(dt: number)
        elapsed += dt
        if wheel and wheel.Parent and wheelCf then
            wheel:PivotTo(wheelCf * CFrame.Angles(0, 0, elapsed * 0.9))
        end
        for _, it in ipairs(animated) do
            if it.mdl.Parent then
                it.mdl:PivotTo(it.cf * CFrame.new(0, math.sin(elapsed * 2.1 + it.phase) * 0.12, 0))
            end
        end
    end)
end

return PlazaAvatarShowcase
