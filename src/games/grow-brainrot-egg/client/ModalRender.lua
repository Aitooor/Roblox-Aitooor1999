--!strict
-- Renders tab contents for GrowBrainrotEgg modal panels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local ModalStore = require(script.Parent.ModalStore)
local UiTheme = require(script.Parent.UiTheme)

local ModalRender = {}
local eggControls = require(script.Parent.EggControls)

function ModalRender.tab(
    tab: string,
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    addCard: (string, Color3, (() -> ())?) -> ()
)
    if ModalStore.render(tab, state, remotes, t, addCard) then
        return
    end
    if tab == "tools" then
        for _, item in ipairs(Tools.list()) do
            local owned = state.ownedTools and state.ownedTools[item.id]
            local txt = t(item.nameKey) .. "\n" .. (if owned then t("owned") else tostring(item.cost))
            addCard(txt, if owned then UiTheme.GREEN else UiTheme.BG_TOP, function()
                remotes.BuyTool:FireServer(item.id)
            end)
        end
    elseif tab == "eggs" then
        eggControls.render(state, remotes, t, addCard)
        for _, egg in ipairs(Eggs.list()) do
            local qty = (state.eggs and state.eggs[egg.id]) or 0
            local price, seconds = Eggs.quote(egg, workspace:GetServerTimeNow())
            local text = t(egg.nameKey) .. "\n" .. t("buy") .. " " .. price
            if seconds > 0 then
                text ..= string.format("  -20%%\n%02d:%02d", math.floor(seconds / 60), seconds % 60)
            end
            addCard(text, if seconds > 0 then UiTheme.GOLD else UiTheme.BG_TOP, function()
                remotes.BuyEgg:FireServer(egg.id, price)
            end)
            if qty > 0 then
                addCard(t(egg.nameKey) .. " x" .. tostring(qty) .. "\n" .. t("hatch"), UiTheme.GREEN, function()
                    eggControls.hatch(remotes, egg.id)
                end)
            end
        end
    elseif tab == "book" then
        addCard(t("best"), UiTheme.GOLD, function()
            remotes.PetOptions:FireServer("best")
        end)
        if state.ownedPasses and state.ownedPasses.super_magnet then
            local title = t("sell")
            addCard(
                title .. "\n" .. (if state.autoSell then "ON" else "OFF"),
                if state.autoSell then UiTheme.GREEN else UiTheme.BG_TOP,
                function()
                    remotes.PetOptions:FireServer(not state.autoSell)
                end
            )
        end
        for _, b in ipairs(Brainrots.list()) do
            local unlocked = state.collection and state.collection[b.id]
            local label = if unlocked then b.name .. "\n" .. b.rarity else "???\n" .. b.rarity
            addCard(label, if unlocked then UiTheme.BG_TOP else UiTheme.BG_DARK, nil)
        end
    elseif tab == "rebirth" then
        local txt = t("rebirth") .. " R" .. tostring(state.rebirths or 0) .. "\n" .. tostring(state.rebirthCost or 5000)
        addCard(txt, UiTheme.GOLD, function()
            remotes.DoRebirth:FireServer()
        end)
    end
end

return ModalRender
