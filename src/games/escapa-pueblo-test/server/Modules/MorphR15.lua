-- Full-character R15 morph swapper for Aura67 Games.
-- Replaces Player.Character with a normalized rig in ReplicatedStorage.SkinsR15["<id>"].
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MorphR15 = {}

local function getTemplate(id, variant)
    if type(id) ~= "number" or id <= 0 then
        return nil
    end
    local folder = ReplicatedStorage:FindFirstChild("SkinsR15")
    if not folder then
        return nil
    end
    if type(variant) == "number" and variant > 1 then
        local varTpl = folder:FindFirstChild(tostring(id) .. "_v" .. tostring(math.floor(variant)))
        if varTpl and varTpl:IsA("Model") then
            return varTpl
        end
    end
    local tpl = folder:FindFirstChild(tostring(id))
    return (tpl and tpl:IsA("Model")) and tpl or nil
end

function MorphR15.hasSkin(id)
    return getTemplate(id, 1) ~= nil
end

function MorphR15.variantCount(id)
    if not getTemplate(id, 1) then
        return 0
    end
    local folder = ReplicatedStorage:FindFirstChild("SkinsR15")
    local count = 1
    for i = 2, 5 do
        local varTpl = folder and folder:FindFirstChild(tostring(id) .. "_v" .. tostring(i))
        if varTpl and varTpl:IsA("Model") then
            count = i
        else
            break
        end
    end
    return count
end

local function copyRuntimeScripts(src, dst)
    for _, name in { "Animate", "Health", "Sound" } do
        if not dst:FindFirstChild(name) then
            local scriptObj = src and src:FindFirstChild(name)
            if scriptObj then
                local clone = scriptObj:Clone()
                if clone:IsA("BaseScript") then
                    clone.Disabled = false
                end
                clone.Parent = dst
            end
        end
    end
end

local function restoreOriginal(player, oldChar)
    if not oldChar or not oldChar:GetAttribute("SkinR15Id") then
        return false
    end
    local savedCF = oldChar:GetPivot()
    player:SetAttribute("CambiandoSkin", true)
    local ok = pcall(function()
        player:LoadCharacter()
    end)
    if ok then
        local started = os.clock()
        repeat
            task.wait()
        until (
                player.Character
                and player.Character ~= oldChar
                and player.Character:FindFirstChild("HumanoidRootPart")
            ) or os.clock() - started > 5
        local newChar = player.Character
        if newChar and newChar ~= oldChar then
            newChar:SetAttribute("SkinR15Swap", true)
            newChar:SetAttribute("Listo", true)
            newChar:PivotTo(savedCF)
        end
    end
    player:SetAttribute("CambiandoSkin", nil)
    return ok
end

function MorphR15.apply(player, id, variant)
    if not player or player:GetAttribute("CambiandoSkin") then
        return false
    end
    local oldChar = player.Character
    if id == 0 then
        return restoreOriginal(player, oldChar)
    end
    local v = (type(variant) == "number" and variant >= 1) and math.floor(variant) or 1
    if oldChar and oldChar:GetAttribute("SkinR15Id") == id and (oldChar:GetAttribute("SkinR15Variant") or 1) == v then
        return true
    end
    local template = getTemplate(id, v)
    if not template then
        return false
    end
    local savedCF = oldChar and oldChar:GetPivot() or CFrame.new(0, 4, 32)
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
    clone:SetAttribute("SkinR15Variant", v)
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

return MorphR15
