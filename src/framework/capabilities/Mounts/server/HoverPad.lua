--!strict
-- Spawns and removes a welded glowing hover-pad under the character's feet.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Garage = require(ReplicatedStorage.Framework.Capability.Mounts.Garage)

local HoverPad = {}
local PAD_NAME = "MountHoverPad"
local BASE_SPEED_ATTR = "MountsBaseWalkSpeed"
local BASE_JUMP_ATTR = "MountsBaseJumpPower"

function HoverPad.unequip(player: Player)
    local char = player.Character
    if not char then
        return
    end
    local existing = char:FindFirstChild(PAD_NAME)
    if existing then
        existing:Destroy()
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local baseSpeed = hum:GetAttribute(BASE_SPEED_ATTR)
        if type(baseSpeed) == "number" then
            hum.WalkSpeed = baseSpeed
        end
        local baseJump = hum:GetAttribute(BASE_JUMP_ATTR)
        if type(baseJump) == "number" then
            hum.JumpPower = baseJump
        end
    end
end

function HoverPad.equip(player: Player, mount: Garage.Mount)
    HoverPad.unequip(player)
    local char = player.Character
    local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
    local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
    if not char or not root or not root:IsA("BasePart") or not hum then
        return
    end
    if type(hum:GetAttribute(BASE_SPEED_ATTR)) ~= "number" then
        hum:SetAttribute(BASE_SPEED_ATTR, hum.WalkSpeed)
    end
    if type(hum:GetAttribute(BASE_JUMP_ATTR)) ~= "number" then
        hum:SetAttribute(BASE_JUMP_ATTR, hum.JumpPower)
    end
    hum.WalkSpeed = (hum:GetAttribute(BASE_SPEED_ATTR) :: number) + mount.SpeedBonus
    hum.JumpPower = (hum:GetAttribute(BASE_JUMP_ATTR) :: number) + mount.JumpBonus

    local pad = Instance.new("Part")
    pad.Name = PAD_NAME
    pad.Size = Vector3.new(3.2, 0.35, 4.4)
    pad.Color = Color3.fromRGB(mount.Color[1], mount.Color[2], mount.Color[3])
    pad.Material = Enum.Material.Neon
    pad.CanCollide = false
    pad.Massless = true
    pad.CFrame = root.CFrame * CFrame.new(0, -3.0, 0)
    pad.Parent = char

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = root
    weld.Part1 = pad
    weld.Parent = pad
end

function HoverPad.disconnect(conns: { any }?)
    for _, conn in ipairs(conns or {}) do
        conn:Disconnect()
    end
end

return HoverPad
