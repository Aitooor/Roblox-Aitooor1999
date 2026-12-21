--!strict
-- Renders tab contents for GrowBrainrotEgg modal panels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local EggControls = require(script.Parent.EggControls)
local FusePanel = require(script.Parent.FusePanel)
local MilestoneCards = require(script.Parent.MilestoneCards)
local ModalStore = require(script.Parent.ModalStore)
local NumberFormat = require(script.Parent.NumberFormat)
local PetActions = require(script.Parent.PetActions)
local TradePanel = require(script.Parent.TradePanel)
local UiTheme = require(script.Parent.UiTheme)

local ModalRender = {}
type AddCard = (string, Color3, (() -> ())?) -> ()

local function renderBook(state: any, remotes: { [string]: RemoteEvent }, t: (string) -> string, add: AddCard)
    PetActions.render(state, remotes, t, add)
    add(t("best"), UiTheme.GOLD, function()
        remotes.PetOptions:FireServer("best")
    end)
    if state.ownedPasses and state.ownedPasses.super_magnet then
        local sellOn, smashOn = state.autoSell == true, state.autoSmash == true
        local onCol, offCol = UiTheme.GREEN, UiTheme.BG_TOP
        add(t("sell") .. (if sellOn then "\nON" else "\nOFF"), if sellOn then onCol else offCol, function()
            remotes.PetOptions:FireServer(not sellOn)
        end)
        add(t("auto_smash") .. (if smashOn then "\nON" else "\nOFF"), if smashOn then onCol else offCol, function()
            remotes.PetOptions:FireServer("autoSmash", not smashOn)
        end)
    end
    MilestoneCards.render(state, remotes, t, add)
    for _, b in ipairs(Brainrots.list()) do
        local ok = state.collection and state.collection[b.id]
        add((if ok then b.name else "???") .. "\n" .. b.rarity, if ok then UiTheme.BG_TOP else UiTheme.BG_DARK, nil)
    end
end

function ModalRender.tab(
    tab: string,
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    add: AddCard,
    onRefresh: () -> ()
)
    if ModalStore.render(tab, state, remotes, t, add) then
        return
    end
    if tab == "tools" then
        local ench = EnchantRules.byId(state.toolEnchant)
        local rollCost = NumberFormat.compact(EnchantRules.rollCost(state.rebirths or 0))
        add(`{t("enchant_roll")} ({if ench then ench.label else "—"})\n{rollCost}`, UiTheme.GOLD, function()
            remotes.RollEnchant:FireServer()
        end)
        for _, item in ipairs(Tools.list()) do
            local owned = state.ownedTools and state.ownedTools[item.id]
            local cost = if owned then t("owned") else NumberFormat.compact(item.cost)
            add(t(item.nameKey) .. "\n" .. cost, if owned then UiTheme.GREEN else UiTheme.BG_TOP, function()
                remotes.BuyTool:FireServer(item.id)
            end)
        end
    elseif tab == "eggs" then
        EggControls.render(state, remotes, t, add, onRefresh)
        local buyQty = EggControls.getQty()
        for _, egg in ipairs(Eggs.list()) do
            local qty = (state.eggs and state.eggs[egg.id]) or 0
            local price, sec = Eggs.quote(egg, workspace:GetServerTimeNow())
            local total = NumberFormat.compact(price * buyQty)
            local sale = if sec > 0 then string.format(" -20%% %02d:%02d", math.floor(sec / 60), sec % 60) else ""
            local text = `{t(egg.nameKey)} ({t("have")} {qty})\n{t("buy")} x{buyQty} · {total}{sale}`
            add(text, if sec > 0 then UiTheme.GOLD else UiTheme.BG_TOP, function()
                remotes.BuyEgg:FireServer(egg.id, price, buyQty)
            end)
            if qty > 0 then
                add(`{t(egg.nameKey)} x{qty}\n{t("hatch")}`, UiTheme.GREEN, function()
                    EggControls.hatch(remotes, egg.id)
                end)
            end
        end
    elseif tab == "fuse" then
        FusePanel.render(state, remotes, t, add)
    elseif tab == "book" then
        renderBook(state, remotes, t, add)
    elseif tab == "rebirth" then
        local cost = NumberFormat.compact(state.rebirthCost or 5000)
        add(`{t("rebirth")} R{state.rebirths or 0}\n{cost}`, UiTheme.GOLD, function()
            remotes.DoRebirth:FireServer()
        end)
    elseif tab == "trade" then
        TradePanel.render(state, remotes, t, add, onRefresh)
    end
end

return ModalRender
