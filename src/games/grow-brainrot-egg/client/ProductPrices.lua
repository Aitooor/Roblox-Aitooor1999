--!strict
local market = game:GetService("MarketplaceService")
local cache: { [string]: number | boolean } = {}
local Prices = {}

function Prices.get(id: number, kind: string, changed: () -> ()): number?
    if id <= 0 then
        return nil
    end
    local key = kind .. ":" .. tostring(id)
    if cache[key] == nil then
        cache[key] = false
        task.spawn(function()
            local infoType = if kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product
            local ok, info = pcall(market.GetProductInfoAsync, market, id, infoType)
            if ok and type(info.PriceInRobux) == "number" and info.PriceInRobux > 0 and info.IsForSale ~= false then
                cache[key] = info.PriceInRobux
            end
            changed()
        end)
    end
    local value = cache[key]
    return if type(value) == "number" then value else nil
end

return Prices
