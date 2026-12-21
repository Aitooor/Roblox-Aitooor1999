--!strict
-- Lightweight server-authoritative 1-for-1 Brainrot creature trading.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local PlayerState = require(script.Parent.PlayerState)
local PlayerTypes = require(script.Parent.PlayerTypes)
local executeSwap = require(script.Parent.TradeSwap)

type PendingTrade = {
    id: string,
    from: Player,
    to: Player,
    fromIdx: number,
    offer: PlayerTypes.CreatureEntry,
}

local TradeService = {}

local function validIndex(list: { any }, raw: any): number?
    local idx = if raw == nil then 1 else tonumber(raw)
    if not idx or idx ~= math.floor(idx) or idx < 1 or idx > #list then
        return nil
    end
    return idx
end

function TradeService.start(remotes: { [string]: RemoteEvent })
    local byPlayer: { [Player]: PendingTrade } = {}

    local function closeTrade(trade: PendingTrade, reason: string)
        byPlayer[trade.from], byPlayer[trade.to] = nil, nil
        for _, plr in ipairs({ trade.from, trade.to }) do
            if plr.Parent == Players then
                remotes.TradeAction:FireClient(plr, "closed", { tradeId = trade.id, reason = reason })
            end
        end
    end

    Players.PlayerRemoving:Connect(function(player: Player)
        if byPlayer[player] then
            closeTrade(byPlayer[player], "left")
        end
    end)

    remotes.TradeAction.OnServerEvent:Connect(function(player: Player, action: any, payload: any)
        local data = if type(payload) == "table" then payload else {}
        if action == "request" then
            local target = if not byPlayer[player] and type(data.targetUserId) == "number"
                then Players:GetPlayerByUserId(data.targetUserId)
                else nil
            if not target or target == player or byPlayer[target] then
                return
            end
            local pFrom, pTo = PlayerState.get(player), PlayerState.get(target)
            local idx = validIndex(pFrom.creatures, data.creatureIndex)
            if not idx or #pTo.creatures < 1 then
                return
            end
            local offer = pFrom.creatures[idx]
            local trade: PendingTrade = {
                id = HttpService:GenerateGUID(false),
                from = player,
                to = target,
                fromIdx = idx,
                offer = offer,
            }
            byPlayer[player], byPlayer[target] = trade, trade
            local inc =
                { tradeId = trade.id, fromUserId = player.UserId, fromName = player.Name, offerCreature = offer }
            local out = { tradeId = trade.id, toUserId = target.UserId, toName = target.Name, offerCreature = offer }
            remotes.TradeAction:FireClient(target, "incoming", inc)
            remotes.TradeAction:FireClient(player, "pending", out)
        elseif action == "accept" then
            local trade = byPlayer[player]
            if not trade or trade.to ~= player or data.tradeId ~= trade.id then
                return
            end
            local toIdx = validIndex(PlayerState.get(player).creatures, data.creatureIndex)
            byPlayer[trade.from], byPlayer[trade.to] = nil, nil
            if
                not toIdx or not executeSwap(trade.from, trade.to, trade.fromIdx, toIdx, trade.offer, trade.id, remotes)
            then
                closeTrade(trade, "invalid")
            end
        elseif action == "decline" then
            local trade = byPlayer[player]
            if trade and (data.tradeId == nil or data.tradeId == trade.id) then
                closeTrade(trade, "declined")
            end
        end
    end)
end

return TradeService
