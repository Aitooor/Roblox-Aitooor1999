--!strict
local Daily = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.Daily)
local redeem = require(script.Parent.EventCodes)
local state = require(script.Parent.PlayerState)

return function(r: any)
    local nextTry = setmetatable({}, { __mode = "k" })
    r.DailyReward.OnServerEvent:Connect(function(player: Player)
        if Daily.claim(state.get(player), os.time()) then
            state.sync(player)
        end
    end)
    r.RedeemCode.OnServerEvent:Connect(function(player: Player, value: any)
        if (nextTry[player] or 0) > os.clock() then
            return
        end
        nextTry[player] = os.clock() + 1
        local es = player.LocaleId:sub(1, 2) == "es"
        if redeem(state.get(player), value, os.time()) then
            state.sync(player)
            r.ToastMsg:FireClient(player, if es then "Código canjeado" else "Code redeemed")
        else
            r.ToastMsg:FireClient(player, if es then "Código inválido o usado" else "Invalid or used code")
        end
    end)
end
