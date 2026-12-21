--!strict
-- Restores the player's original Roblox avatar while preserving position.

local Restore = {}

function Restore.original(player: Player, oldChar: Model?): boolean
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

return Restore
