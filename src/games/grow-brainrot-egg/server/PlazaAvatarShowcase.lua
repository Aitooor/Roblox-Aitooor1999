--!strict
-- Populates the 4 golden pedestals of Vitrina_Avatares with custom R15 avatars and spins HeroSpinWheel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local AnchorUtil = require(script.Parent.AnchorUtil)

local PlazaAvatarShowcase = {}
local spinConn: RBXScriptConnection? = nil

local function placeAvatar(slot: number, src: Model, parent: Folder)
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
        return
    end
    mdl.PrimaryPart = root
    mdl:PivotTo(CFrame.lookAt(pos + Vector3.new(0, 2.0, 0), Vector3.new(0, pos.Y + 2.0, pos.Z)))
    mdl.Parent = parent
end

function PlazaAvatarShowcase.build(root: Folder)
    local skins = ReplicatedStorage:FindFirstChild("SkinsR15")
    if skins then
        local folder = Instance.new("Folder")
        folder.Name, folder.Parent = "AvatarShowcase", root
        for slot = 1, 4 do
            local src = skins:FindFirstChild(tostring(slot))
            if src and src:IsA("Model") then
                placeAvatar(slot, src, folder)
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
    if wheel and wheel:IsA("Model") then
        local baseCf = wheel:GetPivot()
        local elapsed = 0
        spinConn = RunService.Heartbeat:Connect(function(dt: number)
            if not wheel.Parent then
                return
            end
            elapsed += dt
            wheel:PivotTo(baseCf * CFrame.Angles(0, 0, elapsed * 0.9))
        end)
    end
end

return PlazaAvatarShowcase
