--!strict
-- Renders tab contents for GrowBrainrotEgg modal panels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EggMenu = require(script.Parent.EggMenu)
local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local BookTab = require(script.Parent.BookTab)
local FusePanel = require(script.Parent.FusePanel)
local ModalStore = require(script.Parent.ModalStore)
local RewardsMenu = require(script.Parent.RewardsMenu)
local ShopMenu = require(script.Parent.ShopMenu)
local NumberFormat = require(script.Parent.NumberFormat)
local TradePanel = require(script.Parent.TradePanel)
local UiTheme = require(script.Parent.UiTheme)

local ModalRender = {}
type AddCard = (string, Color3, (() -> ())?, any?) -> ()

function ModalRender.tab(
    tab: string,
    state: any,
    remotes: { [string]: RemoteEvent },
    t: (string) -> string,
    add: AddCard,
    onRefresh: () -> (),
    navigate: (string) -> ()
)
    if EggMenu(tab, state, remotes, t, add, onRefresh, navigate) then
        return
    end
    if tab:sub(1, 8) == "product:" then
        require(script.Parent.ProductView)(tab:sub(9), t, add, remotes, navigate, onRefresh)
        return
    end
    if tab == "spin_odds" then
        require(script.Parent.SpinOdds)(t, add, UiTheme)
        return
    end
    if tab == "enchant_odds" then
        require(script.Parent.EnchantOdds)(add, UiTheme)
        return
    end
    if
        RewardsMenu(tab, state, remotes, t, add, navigate)
        or ShopMenu(tab, state, remotes, t, add, navigate, onRefresh)
        or ModalStore.render(tab, state, remotes, t, add)
    then
        return
    end
    if tab == "odds" then
        require(script.Parent.OddsView).render(state, t, add, navigate)
    elseif tab == "settings" then
        local gui = game.Players.LocalPlayer.PlayerGui:FindFirstChild("GrowBrainrotHud")
        if gui then
            local reduced = gui:GetAttribute("ReducedEffects") == true
            local label = if game:GetService("LocalizationService").RobloxLocaleId:sub(1, 2) == "es"
                then "EFECTOS REDUCIDOS"
                else "REDUCED EFFECTS"
            add(label .. "\n" .. (if reduced then "ON" else "OFF"), UiTheme.GREEN, function()
                gui:SetAttribute("ReducedEffects", not reduced)
                navigate("settings")
            end, "auto")
        end
    elseif tab == "pets" or tab == "pet_options" then
        require(script.Parent.PetInventoryCards)(tab, state, remotes, t, add, navigate)
    elseif tab == "tools" then
        local ench = EnchantRules.byId(state.toolEnchant)
        local rollCost = NumberFormat.compact(EnchantRules.rollCost(state.rebirths or 0))
        add(`{t("enchant_roll")} ({if ench then ench.label else "—"})\n{rollCost}`, UiTheme.GOLD, function()
            remotes.RollEnchant:FireServer()
        end, "fuse")
        add(t("odds"), UiTheme.BG_TOP, function()
            navigate("enchant_odds")
        end, "book")
        for _, item in ipairs(Tools.list()) do
            local owned = state.ownedTools and state.ownedTools[item.id]
            local cost = if owned then t("owned") else NumberFormat.compact(item.cost)
            local preview =
                { kind = "tool", id = item.id, color = Color3.fromRGB(item.color[1], item.color[2], item.color[3]) }
            add(t(item.nameKey) .. "\n" .. cost, if owned then UiTheme.GREEN else UiTheme.BG_TOP, function()
                remotes.BuyTool:FireServer(item.id)
            end, preview)
        end
    elseif tab == "fuse" then
        FusePanel.render(state, remotes, t, add)
    elseif tab == "book" then
        BookTab(state, remotes, t, add)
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
