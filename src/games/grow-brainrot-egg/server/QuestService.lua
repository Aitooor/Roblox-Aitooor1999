--!strict
-- Server-authoritative Daily Quest progress recorder and claim handler.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Quests = require(ReplicatedStorage.Games.GrowBrainrotEgg.Quests)
local LocalePack = require(ReplicatedStorage.Games.GrowBrainrotEgg.LocalePack)
local PlayerState = require(script.Parent.PlayerState)

local QuestService = {}

function QuestService.record(player: Player, questId: string, amount: number?)
    local p = PlayerState.peek(player)
    if p then
        Quests.increment(p, questId, amount, os.time())
    end
end

function QuestService.start(remotes: { [string]: RemoteEvent })
    remotes.ClaimQuest.OnServerEvent:Connect(function(player: Player, questId: any)
        if type(questId) ~= "string" then
            return
        end
        local p = PlayerState.get(player)
        local def = Quests.claim(p, questId, os.time())
        if not def then
            return
        end
        if def.coins > 0 then
            PlayerState.addCoins(
                player,
                def.coins,
                Enum.AnalyticsEconomyTransactionType.Gameplay.Name,
                "quest_" .. questId
            )
        end
        if def.freeSpins > 0 then
            p.freeSpins += def.freeSpins
        end
        if def.eggId and def.eggQty > 0 then
            p.eggs[def.eggId] = (p.eggs[def.eggId] or 0) + def.eggQty
        end
        remotes.ToastMsg:FireClient(player, LocalePack.t(PlayerState.locale(player), "toast_quest_claimed"))
        PlayerState.sync(player)
    end)
end

return QuestService
