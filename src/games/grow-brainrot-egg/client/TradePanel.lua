--!strict
-- Clean 1-click Trade panel and live trade status handler.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local UiTheme = require(script.Parent.UiTheme)

local TradePanel = {}

local incoming: any = nil
local pending: any = nil
local offerIndex = 1

local function creatureLabel(entry: any): string
    if type(entry) ~= "table" then
        return "—"
    end
    local b = Brainrots.byId(entry.creatureId)
    return if b then b.name else tostring(entry.creatureId)
end

function TradePanel.bind(remote: RemoteEvent, onUpdate: () -> (), onNotify: (string) -> ())
    remote.OnClientEvent:Connect(function(eventType: string, data: any)
        if eventType == "incoming" then
            incoming = data
            local who = if type(data) == "table" then tostring(data.fromName or "?") else "?"
            onNotify("🤝 " .. who .. " → " .. creatureLabel(data and data.offerCreature))
        elseif eventType == "pending" then
            pending = data
        elseif eventType == "completed" or eventType == "closed" then
            incoming = nil
            pending = nil
        end
        onUpdate()
    end)
end

function TradePanel.render(
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    addCard: (string, Color3, (() -> ())?) -> (),
    onRefresh: () -> ()
)
    local creatures = state.creatures or {}
    if #creatures > 0 then
        offerIndex = ((offerIndex - 1) % #creatures) + 1
        local picked = creatures[offerIndex]
        addCard("Offer #" .. tostring(offerIndex) .. "\n" .. creatureLabel(picked), UiTheme.GOLD, function()
            offerIndex = (offerIndex % #creatures) + 1
            onRefresh()
        end)
    else
        addCard("Offer\n—", UiTheme.BG_DARK, nil)
    end

    if incoming then
        local tradeId = incoming.tradeId
        local summary = tostring(incoming.fromName or "?") .. "\n" .. creatureLabel(incoming.offerCreature)
        addCard(t("accept") .. ": " .. summary, UiTheme.GREEN, function()
            remotes.TradeAction:FireServer("accept", { tradeId = tradeId, creatureIndex = offerIndex })
        end)
        addCard(t("decline") .. "\n" .. tostring(incoming.fromName or "?"), UiTheme.CLOSE_RED, function()
            remotes.TradeAction:FireServer("decline", { tradeId = tradeId })
        end)
    elseif pending then
        local tradeId = pending.tradeId
        addCard(t("cancel") .. "\n" .. tostring(pending.toName or "?"), UiTheme.CLOSE_RED, function()
            remotes.TradeAction:FireServer("decline", { tradeId = tradeId })
        end)
    end

    local others = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Players.LocalPlayer then
            others += 1
            addCard(t("trade") .. "\n" .. p.DisplayName, UiTheme.BG_TOP, function()
                remotes.TradeAction:FireServer("request", { targetUserId = p.UserId, creatureIndex = offerIndex })
            end)
        end
    end
    if others == 0 then
        addCard(t("solo_trade"), UiTheme.BG_DARK, nil)
    end
end

return TradePanel
