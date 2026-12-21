--!strict
local Daily = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.Daily)
local pack = require(game:GetService("ReplicatedStorage").Games.GrowBrainrotEgg.LocalePack)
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
        if redeem(state.get(player), value, os.time()) then
            state.sync(player)
            r.ToastMsg:FireClient(player, pack.t(player.LocaleId, "redeemed"))
        else
            r.ToastMsg:FireClient(player, pack.t(player.LocaleId, "invalid_code"))
        end
    end)
end
