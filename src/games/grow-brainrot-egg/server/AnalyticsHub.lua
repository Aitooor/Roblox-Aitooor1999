--!strict
-- Centralized server-side AnalyticsService wrapper (Economy Sources/Sinks + Custom events).
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local AnalyticsHub = {}
local pending: { [Player]: { amount: number, balance: number } } = {}
local RARE: { [string]: boolean } = { Legendary = true, Mythic = true, Secret = true }

local function emit(
    plr: Player,
    flow: Enum.AnalyticsEconomyFlowType,
    amt: number,
    bal: number,
    tx: string,
    sku: string?
)
    if amt <= 0 then
        return
    end
    pcall(
        AnalyticsService.LogEconomyEvent,
        AnalyticsService,
        plr,
        flow,
        "Coins",
        math.floor(amt),
        math.floor(bal),
        tx,
        sku
    )
end

function AnalyticsHub.coinSource(plr: Player, amt: number, bal: number, tx: string?, sku: string?)
    emit(
        plr,
        Enum.AnalyticsEconomyFlowType.Source,
        amt,
        bal,
        tx or Enum.AnalyticsEconomyTransactionType.Gameplay.Name,
        sku
    )
end

function AnalyticsHub.coinSink(plr: Player, amt: number, bal: number, tx: string?, sku: string?)
    emit(plr, Enum.AnalyticsEconomyFlowType.Sink, amt, bal, tx or Enum.AnalyticsEconomyTransactionType.Shop.Name, sku)
end

function AnalyticsHub.queueCoins(plr: Player, amt: number, bal: number)
    if amt <= 0 then
        return
    end
    local b = pending[plr]
    pending[plr] = if b then { amount = b.amount + amt, balance = bal } else { amount = amt, balance = bal }
end

local function flush(plr: Player)
    local b = pending[plr]
    if b then
        pending[plr] = nil
        AnalyticsHub.coinSource(
            plr,
            b.amount,
            b.balance,
            Enum.AnalyticsEconomyTransactionType.Gameplay.Name,
            "gameplay_earnings"
        )
    end
end

function AnalyticsHub.custom(plr: Player, name: string, value: number, fields: { [string]: any }?)
    pcall(AnalyticsService.LogCustomEvent, AnalyticsService, plr, name, value, fields)
end

function AnalyticsHub.rareHatch(plr: Player, creature: any, mut: any)
    if creature and RARE[creature.rarity] then
        AnalyticsHub.custom(plr, "RarePetHatched", 1, {
            [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = creature.rarity,
            [Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = if mut then mut.id else "normal",
        })
    end
end

task.spawn(function()
    while true do
        task.wait(30)
        for plr in pending do
            flush(plr)
        end
    end
end)
Players.PlayerRemoving:Connect(flush)
return AnalyticsHub
