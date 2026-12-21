--!strict
-- Clones and swaps a normalized R15 rig template onto Player.Character.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Swapper = {}

local function copyRuntimeScripts(src: Model?, dst: Model)
    for _, name in { "Animate", "Health", "Sound" } do
        if not dst:FindFirstChild(name) then
            local obj = src and src:FindFirstChild(name)
            if obj then
                local copy = obj:Clone()
                if copy:IsA("BaseScript") then
                    copy.Disabled = false
                end
                copy.Parent = dst
            end
        end
    end
end

function Swapper.getTemplate(id: number): Model?
    if type(id) ~= "number" or id <= 0 then
        return nil
    end
    local folder = ReplicatedStorage:FindFirstChild("SkinsR15")
    local tpl = folder and folder:FindFirstChild(tostring(id))
    return if tpl and tpl:IsA("Model") then tpl else nil
end

function Swapper.swap(player: Player, id: number): boolean
    local oldChar = player.Character
    if oldChar and oldChar:GetAttribute("SkinR15Id") == id then
        return true
    end
    local template = Swapper.getTemplate(id)
    if not template then
        return false
    end
    local savedCF = if oldChar then oldChar:GetPivot() else CFrame.new(0, 4, 32)
    local oldHum = oldChar and oldChar:FindFirstChildOfClass("Humanoid")
    player:SetAttribute("CambiandoSkin", true)
    local clone = template:Clone()
    clone.Name = player.Name
    for _, inst in clone:GetDescendants() do
        if inst:IsA("BasePart") then
            inst.Anchored = false
        end
    end
    copyRuntimeScripts(oldChar, clone)
    local hum = clone:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        if oldHum then
            hum.WalkSpeed = oldHum.WalkSpeed
            hum.JumpPower = oldHum.JumpPower
            hum.JumpHeight = oldHum.JumpHeight
            hum.UseJumpPower = oldHum.UseJumpPower
        end
    end
    clone:SetAttribute("SkinR15Id", id)
    clone:SetAttribute("SkinR15Swap", true)
    clone:SetAttribute("Listo", true)
    clone:PivotTo(savedCF)
    player.Character = clone
    clone.Parent = workspace
    if oldChar and oldChar ~= clone then
        oldChar:Destroy()
    end
    player:SetAttribute("CambiandoSkin", nil)
    return true
end

return Swapper
