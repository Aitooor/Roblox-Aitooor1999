--!strict
-- Renders tab contents for GrowBrainrotEgg modal panels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrots = require(ReplicatedStorage.Games.GrowBrainrotEgg.Brainrots)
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
    onRefresh: () -> ()
)
    if tab == "wheel" or tab == "season" then
        tab = "rewards"
    end
    if ModalStore.render(tab, state, remotes, t, add) then
        return
    end
    if tab == "pets" then
        add("EQUIPAR MEJORES\n⚡ Máx CPS", UiTheme.GOLD, function()
            remotes.ManagePets:FireServer("equip_best")
        end)
        add("FUSIÓN x3\nCombinar repetidos", Color3.fromRGB(168, 72, 232), function()
            FusePanel.render(state, remotes, t, add)
        end)
        for _, c in ipairs(state.creatures or {}) do
            local b = Brainrots.byId(c.creatureId) or Brainrots.list()[1]
            local col = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
            local cps = NumberFormat.compact(c.baseCps or c.cps or b.baseCps or 1)
            add(`{b.name}\n+{cps}/s • {c.mutationId or "normal"}`, col, function()
                remotes.ManagePets:FireServer("equip_best")
            end, { kind = "pet", id = b.id, color = col })
        end
    elseif tab == "tools" then
        local ench = EnchantRules.byId(state.toolEnchant)
        local rollCost = NumberFormat.compact(EnchantRules.rollCost(state.rebirths or 0))
        add(`{t("enchant_roll")} ({if ench then ench.label else "—"})\n{rollCost}`, UiTheme.GOLD, function()
            remotes.RollEnchant:FireServer()
        end)
        for _, item in ipairs(Tools.list()) do
            local owned = state.ownedTools and state.ownedTools[item.id]
            local cost = if owned then t("owned") else NumberFormat.compact(item.cost)
            local preview = { kind = "tool", id = item.id, color = if owned then UiTheme.GREEN else UiTheme.BORDER }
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
            local preview = { kind = "egg", id = egg.id, color = Color3.fromRGB(168, 108, 255) }
            add(text, if sec > 0 then UiTheme.GOLD else UiTheme.BG_TOP, function()
                remotes.BuyEgg:FireServer(egg.id, price, buyQty)
            end, preview)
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
