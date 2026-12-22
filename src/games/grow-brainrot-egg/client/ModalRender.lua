--!strict
-- Renders tab contents for GrowBrainrotEgg modal panels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Eggs = require(ReplicatedStorage.Games.GrowBrainrotEgg.Eggs)
local EnchantRules = require(ReplicatedStorage.Games.GrowBrainrotEgg.EnchantRules)
local Tools = require(ReplicatedStorage.Games.GrowBrainrotEgg.Tools)
local BookTab = require(script.Parent.BookTab)
local EggControls = require(script.Parent.EggControls)
local FusePanel = require(script.Parent.FusePanel)
local ModalStore = require(script.Parent.ModalStore)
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
    if tab == "wheel" or tab == "season" then
        tab = "rewards"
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
    if ModalStore.render(tab, state, remotes, t, add, navigate, onRefresh) then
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
            end)
        end
    elseif tab == "pets" then
        require(script.Parent.PetInventoryCards)(state, remotes, add, navigate)
    elseif tab == "tools" then
        local ench = EnchantRules.byId(state.toolEnchant)
        add(t("odds") .. "\n" .. t("tools"), UiTheme.BG_TOP, function()
            navigate("enchant_odds")
        end)
        local rollCost = NumberFormat.compact(EnchantRules.rollCost(state.rebirths or 0))
        add(`{t("enchant_roll")} ({if ench then ench.label else "—"})\n{rollCost}`, UiTheme.GOLD, function()
            remotes.RollEnchant:FireServer()
        end)
        for _, item in ipairs(Tools.list()) do
            local owned = state.ownedTools and state.ownedTools[item.id]
            local cost = if owned then t("owned") else NumberFormat.compact(item.cost)
            local preview =
                { kind = "tool", id = item.id, color = Color3.fromRGB(item.color[1], item.color[2], item.color[3]) }
            add(t(item.nameKey) .. "\n" .. cost, if owned then UiTheme.GREEN else UiTheme.BG_TOP, function()
                remotes.BuyTool:FireServer(item.id)
            end, preview)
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
            local preview =
                { kind = "egg", id = egg.id, color = Color3.fromRGB(egg.color[1], egg.color[2], egg.color[3]) }
            add(text, if sec > 0 then UiTheme.GOLD else UiTheme.BG_TOP, function()
                remotes.BuyEgg:FireServer(egg.id, price, buyQty)
            end, preview)
            add(t("odds") .. "\n" .. t(egg.nameKey), UiTheme.BG_TOP, function()
                require(script.Parent.OddsView).select(egg.id)
                navigate("odds")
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
