--!strict
-- MorphR15 (server): exposes safe R15 character morphing API.

local Restore = require(script.Restore)
local Swapper = require(script.Swapper)

local MorphR15 = { Id = "MorphR15" }

function MorphR15.Init(_ctx: any): any
    local function hasSkin(id: number): boolean
        return Swapper.getTemplate(id) ~= nil
    end

    local function apply(player: Player, id: number): boolean
        if not player or player:GetAttribute("CambiandoSkin") then
            return false
        end
        if id == 0 then
            return Restore.original(player, player.Character)
        end
        return Swapper.swap(player, id)
    end

    return {
        hasSkin = hasSkin,
        apply = apply,
    }
end

return MorphR15
