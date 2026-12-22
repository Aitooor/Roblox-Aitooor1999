--!strict
local service = game:GetService("PolicyService")
local cache: { [Player]: any } = setmetatable({}, { __mode = "k" }) :: any
local Policy = {}

function Policy.info(player: Player): any?
    if cache[player] then
        return cache[player]
    end
    local ok, info = pcall(service.GetPolicyInfoForPlayerAsync, service, player)
    if ok and type(info) == "table" then
        cache[player] = info
        return info
    end
    return nil
end

function Policy.randomAllowed(player: Player): boolean
    local info = Policy.info(player)
    return info ~= nil and info.ArePaidRandomItemsRestricted == false
end

function Policy.tradeAllowed(player: Player): boolean
    local info = Policy.info(player)
    return info ~= nil and info.IsPaidItemTradingAllowed == true
end

game:GetService("Players").PlayerRemoving:Connect(function(player)
    cache[player] = nil
end)
return Policy
