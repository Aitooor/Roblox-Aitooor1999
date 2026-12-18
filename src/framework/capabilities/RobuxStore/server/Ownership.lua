--!strict
-- Ownership: tracks per-player pass ownership, one-time purchases, and permanent perks.

local MarketplaceService = game:GetService("MarketplaceService")

local Ownership = {}

function Ownership.create()
    local ownedPasses: { [Player]: { [string]: boolean } } = {}
    local boughtOneTime: { [Player]: { [string]: boolean } } = {}
    local perks: { [Player]: { [string]: boolean } } = {}
    local monetization: any = nil

    local function ensure(map: { [Player]: { [string]: boolean } }, player: Player): { [string]: boolean }
        if not map[player] then
            map[player] = {}
        end
        return map[player]
    end

    local function checkPass(player: Player, item: any): boolean
        local cached = ownedPasses[player]
        if cached and cached[item.Id] then
            return true
        end
        if monetization and type(monetization.ownsPass) == "function" and monetization.ownsPass(player, item.Id) then
            ensure(ownedPasses, player)[item.Id] = true
            return true
        end
        if item.PassId <= 0 then
            return false
        end
        local ok, owns = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, item.PassId)
        end)
        if ok and owns then
            ensure(ownedPasses, player)[item.Id] = true
            if item.PerkKey ~= "" then
                ensure(perks, player)[item.PerkKey] = true
            end
            return true
        end
        return false
    end

    return {
        ownedPasses = ownedPasses,
        boughtOneTime = boughtOneTime,
        checkPass = checkPass,
        markPass = function(player: Player, id: string)
            ensure(ownedPasses, player)[id] = true
        end,
        markOneTime = function(player: Player, id: string)
            ensure(boughtOneTime, player)[id] = true
        end,
        grantPerk = function(player: Player, perkKey: string)
            if perkKey ~= "" then
                ensure(perks, player)[perkKey] = true
            end
        end,
        hasPerk = function(player: Player, perkKey: string): boolean
            local map = perks[player]
            return if map then map[perkKey] == true else false
        end,
        setMonetization = function(api: any)
            monetization = api
        end,
        clear = function(player: Player)
            ownedPasses[player] = nil
            boughtOneTime[player] = nil
            perks[player] = nil
        end,
    }
end

return Ownership
